//
//  HabitRowView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

struct HabitRowView: View {
    let habit: Habit
    let date: Date
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
   
    private var isCompleted: Bool {
        HabitUtils.isCompleted(habit: habit, date: date)
    }
//
//    private var isCompleted: Bool = {HabitUtils.isCompleted(habit: habit, date: date)}
//    private var isCompleted: Bool {
//        let calendar = Calendar.current
//        let dayStart = calendar.startOfDay(for: date)
//        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
//        
//        return habit.completions.contains { completion in
//            completion.status == .completed &&
//            completion.date >= dayStart &&
//            completion.date < dayEnd
//        }
//    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon and color
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title3)
            }
            
            // Habit info
            VStack(alignment: .leading, spacing: 8) {
                Text(habit.name)
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                            

                    Label("\(habit.currentStreak)", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    
                    if habit.type != .boolean, let unit = habit.unit {
                        Text("\(habit.targetValue) \(unit)")
                            .font(.callout)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                    }
                
            }
            // Compact heatmap for this habit (last 30 days)
            HabitHeatmapView(habit: habit)
         
            Spacer()
            // Completion button
            Button(action: toggleCompletion) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? habit.swiftUIColor : Color.primaryBorderLight.opacity(colorScheme == .dark ? 0.2 : 0.3))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: isCompleted ? "checkmark" : "plus")
                        .foregroundColor(isCompleted ? .white : Color.textSecondary(for: colorScheme))
                        .font(.headline)
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .opacity(isCompleted ? 0.7 : 1.0)
        .listRowBackground(
            colorScheme == .light ? Color.lightBackground : Color.darkBackground
        )
    }
    
    private func toggleCompletion() {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        if isCompleted {
            // Remove completion
            habit.completions?.removeAll { completion in
                completion.status == .completed &&
                completion.date >= dayStart &&
                completion.date < dayEnd
            }
            habit.totalCompletions = max(0, habit.totalCompletions - 1)
            habit.totalAttempts = max(0, habit.totalAttempts - 1)
            habit.updateStreak()
        } else {
            // Add completion
            habit.completeToday()
        }
        
        try? modelContext.save()
    }
}
