//
//  CompletionSheetView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation


// MARK: - Completion Sheet View

struct CompletionSheetView: View {
    let habit: Habit
    @Binding var value: Int
    @Binding var notes: String
    @Binding var mood: Int
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Completion Details") {
                    if habit.type == .boolean {
                        Toggle("Completed", isOn: Binding(
                            get: { value == 1 },
                            set: { value = $0 ? 1 : 0 }
                        ))
                    } else {
                        HStack {
                            Text("Value")
                            Spacer()
                            Stepper(value: $value, in: 0...habit.targetValue * 2) {
                                HStack {
                                    Text("\(value)")
                                        .fontWeight(.medium)
                                    if let unit = habit.unit {
                                        Text(unit)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                        
                        Text("Target: \(habit.targetValue)\(habit.unit ?? "")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Mood") {
                    HStack {
                        Text("How did you feel?")
                        Spacer()
                        
                        HStack(spacing: 8) {
                            ForEach(1...5, id: \.self) { rating in
                                Button(action: { mood = rating }) {
                                    Image(systemName: rating <= mood ? "star.fill" : "star")
                                        .foregroundColor(rating <= mood ? .yellow : .gray)
                                        .font(.title3)
                                }
                            }
                        }
                    }
                }
                
                Section("Notes") {
                    TextField("Add notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Log Completion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveCompletion()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveCompletion() {
        let status: CompletionStatus
        if value == 0 {
            status = .missed
        } else if value >= habit.targetValue {
            status = .completed
        } else {
            status = .partial
        }
        
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: value,
            status: status,
            notes: notes.isEmpty ? nil : notes,
            mood: mood
        )
        
        modelContext.insert(completion)
        
        if status == .completed {
            habit.totalCompletions += 1
        }
        habit.totalAttempts += 1
        habit.updateStreak()
        
        try? modelContext.save()
        dismiss()
    }
}
