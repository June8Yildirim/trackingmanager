//
//  MoodSelectionSheet.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-05.
//


import SwiftData
import SwiftUI

struct MoodSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let selectedDate: Date
    @Binding var selectedMood: MoodType?
    @Binding var noteText: String
    @State private var isShowingMood: Bool = false
    @Query(sort: \EmojiItem.timestamp) private var emojiItems: [EmojiItem]
    @State private var editingMood: EmojiItem?
    @State private var creatingMood = false
    @State private var selectedCustomID: UUID?

    private var customMoods: [EmojiItem] { emojiItems.filter(\.isCustomMood) }

    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }

    private var gridColumns: Int {
        isIPad ? 5 : 3
    }

    private var buttonSize: CGFloat {
        isIPad ? 100 : 80
    }

    private var emojiSize: CGFloat {
        isIPad ? 40 : 32
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack {
                    Text(
                        "Select Mood for \(selectedDate.formatted(date: .abbreviated, time: .omitted))"
                    )
                    .font(.headline)
                    .padding()

                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: gridColumns),
                        spacing: 16
                    ) {
                        ForEach(MoodType.allCases, id: \.self) { mood in
                            Button(action: {
                                selectedMood = mood
                                selectedCustomID = nil
                                CustomMoodSelection.shared.pendingID = nil
                                isShowingMood = true
                            }) {
                                VStack {
                                    Text(mood.emoji)
                                        .font(.system(size: emojiSize))
                                    Text(mood.rawValue.capitalized)
                                        .font(isIPad ? .subheadline : .caption)
                                        .foregroundColor(.primary)
                                }
                                .frame(width: buttonSize, height: buttonSize)
                                .background(
                                    selectedMood == mood && selectedCustomID == nil
                                        ? mood.color.opacity(0.3)
                                        : Color.gray.opacity(0.1)
                                )
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            selectedMood == mood && selectedCustomID == nil
                                                ? mood.color : Color.clear,
                                            lineWidth: 2
                                        )
                                )
                            }
                        }

                        // The user's own moods, then a tile to make a new one
                        ForEach(customMoods) { item in
                            let isSelected = selectedCustomID == item.id
                            Button {
                                selectedMood = item.baseMood
                                selectedCustomID = item.id
                                CustomMoodSelection.shared.pendingID = item.id
                                isShowingMood = true
                            } label: {
                                VStack {
                                    Text(item.symbol)
                                        .font(.system(size: emojiSize))
                                    Text(item.title)
                                        .font(isIPad ? .subheadline : .caption)
                                        .foregroundColor(.primary)
                                        .lineLimit(1)
                                }
                                .frame(width: buttonSize, height: buttonSize)
                                .background(isSelected ? item.swiftUIColor.opacity(0.3) : item.swiftUIColor.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(isSelected ? item.swiftUIColor : item.swiftUIColor.opacity(0.35),
                                                lineWidth: isSelected ? 2 : 1)
                                )
                            }
                            .contextMenu {
                                Button { editingMood = item } label: { Label("Edit Mood", systemImage: "pencil") }
                            }
                            .accessibilityHint("Touch and hold to edit")
                        }

                        Button {
                            creatingMood = true
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: emojiSize * 0.75, weight: .semibold))
                                Text("New mood")
                                    .font(isIPad ? .subheadline : .caption)
                            }
                            .foregroundStyle(Color.accent)
                            .frame(width: buttonSize, height: buttonSize)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color.accent.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                            )
                        }
                        .accessibilityLabel("Make a new mood")
                    }
                    .padding()
                }
            }

            .sheet(item: $editingMood) { MoodEditorSheet(item: $0) }
            .sheet(isPresented: $creatingMood) {
                // A new mood is picked straight away
                MoodEditorSheet(item: nil) { item in
                    selectedMood = item.baseMood
                    selectedCustomID = item.id
                    CustomMoodSelection.shared.pendingID = item.id
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(450))
                        isShowingMood = true
                    }
                }
            }
            .sheet(isPresented:$isShowingMood){
                NoteInputSheet(
                                   selectedDate: selectedDate,
                                   selectedMood: $selectedMood,
                                   noteText: $noteText,
                                   isShowingMood: $isShowingMood
                               )
            }
            .onChange(of: isShowingMood) {
                if !isShowingMood {
                    dismiss()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
