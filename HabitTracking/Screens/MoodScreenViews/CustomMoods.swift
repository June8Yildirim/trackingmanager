//
//  CustomMoods.swift
//  HabitTracking
//
//  Moods the user makes: an emoji, a name, a color and a feeling. They appear in the mood
//  picker after the built-in moods, and are managed in Settings → Moods.
//

import SwiftUI
import SwiftData

/// The custom mood picked in the mood grid, waiting to be saved by the note sheet.
@MainActor
final class CustomMoodSelection {
    static let shared = CustomMoodSelection()
    var pendingID: UUID?
}

// MARK: - Editor

struct MoodEditorSheet: View {
    /// nil = a new mood.
    let item: EmojiItem?
    var onSaved: ((EmojiItem) -> Void)? = nil

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var emoji: String
    @State private var name: String
    @State private var colorHex: String
    @State private var feeling: MoodCategory
    @State private var confirmingDelete = false
    @FocusState private var emojiFocused: Bool

    private static let suggestions = ["🥳", "😤", "🤯", "🥱", "🤒", "🫠", "😎", "🤗", "😇", "🥺",
                                      "😶‍🌫️", "🙃", "💪", "🧘", "☕️", "🌧️", "🌈", "🔥", "💤", "🎉"]

    init(item: EmojiItem?, onSaved: ((EmojiItem) -> Void)? = nil) {
        self.item = item
        self.onSaved = onSaved
        _emoji = State(initialValue: item?.symbol ?? "🙂")
        _name = State(initialValue: item?.title ?? "")
        _colorHex = State(initialValue: item.map { Ink.nearest(toHex: $0.color).hex } ?? Ink.marigold.hex)
        _feeling = State(initialValue: item?.feeling ?? .positive)
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var color: Color { Color(hex: colorHex) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 16) {
                        // Typing on the emoji keyboard keeps only the last emoji entered
                        TextField("", text: $emoji)
                            .font(.system(size: 44))
                            .multilineTextAlignment(.center)
                            .frame(width: 76, height: 76)
                            .background(color.opacity(0.22), in: Circle())
                            .overlay(Circle().strokeBorder(color.opacity(0.6), lineWidth: 1.5))
                            .focused($emojiFocused)
                            .onChange(of: emoji) { _, newValue in
                                let last = newValue.last.map(String.init) ?? ""
                                if last != newValue { emoji = last }
                            }
                            .accessibilityLabel("Emoji")
                        VStack(alignment: .leading, spacing: 4) {
                            TextField("Mood name", text: $name)
                                .font(.title3.weight(.semibold))
                                .textInputAutocapitalization(.words)
                            Text("Tap the circle and pick any emoji")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Self.suggestions, id: \.self) { suggestion in
                                Button(suggestion) { emoji = suggestion }
                                    .font(.title2)
                                    .frame(width: 40, height: 40)
                                    .background(emoji == suggestion ? color.opacity(0.25) : Color.clear,
                                                in: RoundedRectangle(cornerRadius: 10))
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Section {
                    Picker("Feeling", selection: $feeling) {
                        Text("Positive").tag(MoodCategory.positive)
                        Text("Neutral").tag(MoodCategory.neutral)
                        Text("Negative").tag(MoodCategory.negative)
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Feeling")
                } footer: {
                    Text("Used for your mood score, the day's weather and reports.")
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 12) {
                        ForEach(Ink.allCases) { ink in
                            let isSelected = colorHex == ink.hex
                            Button {
                                colorHex = ink.hex
                            } label: {
                                Circle()
                                    .fill(ink.color)
                                    .frame(width: 32, height: 32)
                                    .overlay {
                                        if isSelected {
                                            Image(systemName: "checkmark")
                                                .font(.footnote.weight(.bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .padding(3)
                                    .overlay(Circle().strokeBorder(isSelected ? ink.color : .clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(ink.name)
                            .accessibilityAddTraits(isSelected ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                }

                if item != nil {
                    Section {
                        Button("Delete Mood", role: .destructive) { confirmingDelete = true }
                    } footer: {
                        Text("Days you already logged with it keep their emoji and name.")
                    }
                }
            }
            .navigationTitle(item == nil ? "New Mood" : "Edit Mood")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(trimmedName.isEmpty || emoji.isEmpty)
                }
            }
            .confirmationDialog("Delete \(item?.title ?? "mood")?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("Delete Mood", role: .destructive) { delete() }
            }
        }
    }

    private func save() {
        let target = item ?? EmojiItem(symbol: emoji, timestamp: Date(), title: trimmedName,
                                       color: colorHex, category: EmojiItem.customPrefix + feeling.rawValue)
        target.symbol = emoji
        target.title = trimmedName
        target.color = colorHex
        target.feeling = feeling
        if item == nil {
            modelContext.insert(target)
        } else {
            // Past days logged with this mood show the change too
            let id = target.id
            let logged = (try? modelContext.fetch(FetchDescriptor<Mood>(predicate: #Predicate { $0.customMoodID == id }))) ?? []
            for mood in logged {
                mood.applyCustom(target)
                mood.updatedAt = Date()
            }
        }
        try? modelContext.save()
        onSaved?(target)
        dismiss()
    }

    private func delete() {
        guard let item else { return }
        // Logged days keep the emoji, name and color they were saved with
        let id = item.id
        let logged = (try? modelContext.fetch(FetchDescriptor<Mood>(predicate: #Predicate { $0.customMoodID == id }))) ?? []
        for mood in logged { mood.customMoodID = nil }
        modelContext.delete(item)
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Library (Settings → Moods)

struct MoodLibraryView: View {
    @Query(sort: \EmojiItem.timestamp) private var items: [EmojiItem]
    @State private var editing: EmojiItem?
    @State private var showingNew = false

    private var customMoods: [EmojiItem] { items.filter(\.isCustomMood) }

    var body: some View {
        Form {
            Section {
                if customMoods.isEmpty {
                    Text("No moods of your own yet. Add one with its own emoji, name and color.")
                        .foregroundStyle(.secondary)
                }
                ForEach(customMoods) { item in
                    Button {
                        editing = item
                    } label: {
                        CustomMoodRow(item: item)
                    }
                    .tint(.primary)
                }
                Button {
                    showingNew = true
                } label: {
                    Label("New Mood", systemImage: "plus.circle.fill")
                }
            } header: {
                Text("Your moods")
            } footer: {
                Text("They appear after the built-in moods when you log how you feel.")
            }

            Section("Built-in moods") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                    ForEach(MoodType.allCases, id: \.self) { mood in
                        Text(mood.emoji)
                            .font(.title2)
                            .accessibilityLabel(mood.name)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Moods")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editing) { MoodEditorSheet(item: $0) }
        .sheet(isPresented: $showingNew) { MoodEditorSheet(item: nil) }
    }
}

struct CustomMoodRow: View {
    let item: EmojiItem

    var body: some View {
        HStack(spacing: 12) {
            Text(item.symbol)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(item.swiftUIColor.opacity(0.22), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.headline)
                Text(item.feeling.rawValue).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}
