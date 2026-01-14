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
    let selectedDate: Date
    @Binding var selectedMood: MoodType?
    @Binding var noteText: String
    @State private var isShowingMood: Bool = false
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
                            isShowingMood = true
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
