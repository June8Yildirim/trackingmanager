//
//  MoodInputSheet.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftData
import SwiftUI


// Mood Selection Sheet
struct MoodSelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    let selectedDate: Date
    @Binding var selectedMood: MoodType?
    @Binding var noteText: String
    @Binding var showingNoteInput: Bool
    @Binding var showingMoodSelection: Bool

    var body: some View {
        NavigationView {
            VStack {
                Text(
                    "Select Mood for \(selectedDate.formatted(date: .abbreviated, time: .omitted))"
                )
                .font(.headline)
                .padding()

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 3),
                    spacing: 16
                ) {
                    ForEach(MoodType.allCases, id: \.self) { mood in
                        Button(action: {
                            selectedMood = mood
                            showingNoteInput = true
                            showingMoodSelection = false
                        }) {
                            VStack {
                                Text(mood.emoji)
                                    .font(.system(size: 32))
                                Text(mood.rawValue.capitalized)
                                    .font(.caption)
                                    .foregroundColor(.primary)
                            }
                            .frame(width: 80, height: 80)
                            .background(
                                selectedMood == mood
                                    ? mood.color.opacity(0.3)
                                    : Color.gray.opacity(0.1)
                            )
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        selectedMood == mood
                                            ? mood.color : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                        }
                    }
                }
                .padding()

                Spacer()

                Button("Cancel") {
                    dismiss()
                }
                .padding()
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
// Note Input Sheet
struct NoteInputSheet: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let selectedDate: Date
    @Binding var selectedMood: MoodType?
    @Binding var noteText: String
    @Binding var showingNoteInput: Bool
    private let calendar = Calendar.current

    var body: some View {
        NavigationView {
            VStack {
                if let mood = selectedMood {
                    HStack {
                        Text(mood.emoji)
                            .font(.title2)
                        Text(mood.rawValue.capitalized)
                            .font(.headline)
                            .foregroundColor(mood.color)
                    }
                    .padding()
                }

                TextEditor(text: $noteText)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    .padding()
                    .frame(minHeight: 150)

                Spacer()

                Button("Save Without Note") {
                    saveMood(note: nil)
                }
                .padding()
            }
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
                    .disabled(selectedMood == nil)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func saveMood(note: String?) {
        guard let moodType = selectedMood else { return }
        
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        // Check if mood already exists for this date
        if let existingMood = moods.first(where: { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }) {
            // Update existing mood
            existingMood.moodType = moodType
            existingMood.note = note
            existingMood.updatedAt = Date()
        } else {
            // Create new mood
            let newMood = Mood(date: dayStart, moodType: moodType, note: note)
            modelContext.insert(newMood)
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Failed to save mood: \(error)")
        }
        
        dismiss()
    }
}
