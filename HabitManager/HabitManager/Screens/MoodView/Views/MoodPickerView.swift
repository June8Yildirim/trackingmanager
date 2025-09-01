import SwiftData
//
//  MoodPickerView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//
import SwiftUI

// MARK: - SwiftUI View for Mood Selection
//struct MoodPickerView: View {
//    @Environment(\.dismiss) private var dismiss
//    @Binding var selectedDate: Date
//    // Access the SwiftData model context to save changes
//    @Environment(\.modelContext) private var modelContext
//    @Environment(MoodTracker.self) private var moodTracker
//    @State private var selectedMood: MoodType?
//    //    @State private var selectedEmoji: EmojiItem?
//    @State private var noteText: String = ""
//    //    @Query(sort: \EmojiItem.timestamp) private var moodEmojiList: [EmojiItem]
//    //        let moods: [MoodType] = MoodType.allCases
//    let columns = Array(repeating: GridItem(.flexible()), count: 4)
//
//    var body: some View {
//        VStack {
//            LazyVGrid(columns: columns, spacing: 16) {
//                ForEach(MoodType.allCases) { mood in
//                    Button(action: {
//                        selectedMood = mood
//                    }) {
//                        VStack {
//                            Text(mood.emoji)
//                                .font(.system(size: 32))
//                            Text(mood.name)
//                                .font(.caption)
//                                .foregroundColor(.primary)
//                        }
//                        .frame(width: 80, height: 80)
//                        .background(
//                            selectedMood == mood
//                                ? mood.color.opacity(0.3)
//                                : Color.gray.opacity(0.1)
//                        )
//                        .cornerRadius(12)
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 12)
//                                .stroke(
//                                    selectedMood == mood
//                                        ? mood.color : Color.clear,
//                                    lineWidth: 2
//                                )
//                        )
//                    }
//                }
//
//            }
//            .padding()
//            TextField("Add a note (optional)", text: $noteText)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//                .padding()
//
//            Button("Save Mood") {
//                if let mood = selectedMood {
//                    moodTracker.addMood(mood)
//                    selectedMood = nil
//                    noteText = ""
//                    dismiss()
//                }
//            }.disabled(selectedMood == nil)
//                .padding()
//        }
//    }
//}
// Mood Selection Sheet
struct MoodSelectionSheet: View {
    @Environment(MoodTracker.self) private var moodTracker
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
    @Environment(MoodTracker.self) private var moodTracker
    @Environment(\.dismiss) private var dismiss
    let selectedDate: Date
    @Binding var selectedMood: MoodType?
    @Binding var noteText: String
    @Binding var showingNoteInput: Bool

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
    }

    private func saveMood(note: String?) {
        guard let mood = selectedMood else { return }
        moodTracker.addOrUpdateMood(
            for: selectedDate,
            moodType: mood,
            note: note
        )
        dismiss()
    }
}
