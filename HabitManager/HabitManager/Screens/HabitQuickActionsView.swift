//
//  HabitQuickActionsView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Quick Actions View

struct HabitQuickActionsView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingCompletionSheet = false
    @State private var completionValue = 1
    @State private var completionNotes = ""
    @State private var mood = 3
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Today's Action")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if habit.isCompletedToday {
                // Already completed
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Completed Today")
                            .font(.body)
                            .fontWeight(.medium)
                        
                        if let completion = habit.todaysCompletion {
                            Text(completion.displayValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    Button("Edit") {
                        showingCompletionSheet = true
                    }
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.systemGray5))
                    .cornerRadius(8)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            } else {
                // Not completed yet
                HStack(spacing: 12) {
                    Button("Complete") {
                        completeHabit()
                    }
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(habit.swiftUIColor)
                    .cornerRadius(12)
                    
                    if habit.type != .boolean {
                        Button("Custom") {
                            showingCompletionSheet = true
                        }
                        .font(.body)
                        .foregroundColor(habit.swiftUIColor)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(habit.swiftUIColor.opacity(0.2))
                        .cornerRadius(12)
                    }
                    
                    Button("Skip") {
                        skipHabit()
                    }
                    .font(.body)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
        }
        .sheet(isPresented: $showingCompletionSheet) {
            CompletionSheetView(
                habit: habit,
                value: $completionValue,
                notes: $completionNotes,
                mood: $mood
            )
        }
    }
    
    private func completeHabit() {
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: habit.targetValue,
            status: .completed,
            mood: 3
        )
        
        modelContext.insert(completion)
        habit.totalCompletions += 1
        habit.totalAttempts += 1
        habit.updateStreak()
        
        try? modelContext.save()
    }
    
    private func skipHabit() {
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: 0,
            status: .skipped
        )
        
        modelContext.insert(completion)
        habit.totalAttempts += 1
        
        try? modelContext.save()
    }
}

