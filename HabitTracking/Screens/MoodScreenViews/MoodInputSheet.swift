//
//  MoodInputSheet.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftData
import SwiftUI

// Note Input Sheet
struct NoteInputSheet: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let selectedDate: Date
    @Binding var selectedMood: MoodType?
    @Binding var noteText: String
    @Binding var isShowingMood: Bool
     private let calendar = Calendar.current
    @State private var selectedTags: Set<MoodTag> = []
    @Query private var emojiItems: [EmojiItem]

    /// The custom mood picked in the grid, if any.
    private var pendingCustomMood: EmojiItem? {
        guard let id = CustomMoodSelection.shared.pendingID else { return nil }
        return emojiItems.first { $0.id == id }
    }

    var body: some View {
        NavigationView {
            ScrollView {
            VStack(alignment: .leading) {
                if let custom = pendingCustomMood {
                    HStack {
                        Text(custom.symbol)
                            .font(.title2)
                        Text(custom.title)
                            .font(.headline)
                            .foregroundColor(custom.swiftUIColor)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                } else if let mood = selectedMood {
                    HStack {
                        Text(mood.emoji)
                            .font(.title2)
                        Text(mood.rawValue.capitalized)
                            .font(.headline)
                            .foregroundColor(mood.color)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                }

                tagPicker
                    .padding(.horizontal)

                Text("Note")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal)
                    .padding(.top, 12)
                TextEditor(text: $noteText)
                    .frame(height: 140)
                    .padding(8)
                    .scrollContentBackground(.hidden)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)

                Button("Save Without Note") {
                    saveMood(note: nil)
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
            }
            .onAppear(perform: loadExistingTags)
            .navigationTitle("Add Note (Optional)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveMood(note: noteText.isEmpty ? nil : noteText)
                    }
               //     .disabled(selectedMood == nil)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    /// Optional "what was today about?" chips.
    private var tagPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What was today about?")
                .font(.subheadline.weight(.semibold))
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                ForEach(MoodTag.allCases) { tag in
                    let isOn = selectedTags.contains(tag)
                    Button {
                        if isOn { selectedTags.remove(tag) } else { selectedTags.insert(tag) }
                    } label: {
                        Label(tag.name, systemImage: tag.icon)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(isOn ? (selectedMood?.color ?? .accentColor).opacity(0.25) : Color.gray.opacity(0.1),
                                        in: Capsule())
                            .overlay(Capsule().stroke(isOn ? (selectedMood?.color ?? .accentColor) : .clear, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
        }
    }

    private var existingMoodForDate: Mood? {
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        return moods.first { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }
    }

    private func loadExistingTags() {
        selectedTags = Set(existingMoodForDate?.tags ?? [])
    }

    private func saveMood(note: String?) {
        guard let moodType = selectedMood else { return }
        
        let dayStart = calendar.startOfDay(for: selectedDate)
        
        let tags = MoodTag.allCases.filter { selectedTags.contains($0) }
        
        // Check if mood already exists for this date
        if let existingMood = existingMoodForDate {
            // Update existing mood
            existingMood.moodType = moodType
            existingMood.applyCustom(pendingCustomMood)
            existingMood.note = note
            existingMood.tags = tags
            existingMood.updatedAt = Date()
        } else {
            // Create new mood
            let newMood = Mood(date: dayStart, moodType: moodType, note: note)
            newMood.applyCustom(pendingCustomMood)
            newMood.tags = tags
            modelContext.insert(newMood)
        }
        CustomMoodSelection.shared.pendingID = nil
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to save mood: \(error)")
        }
        isShowingMood = false
        dismiss()
    }
}
