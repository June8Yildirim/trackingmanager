//
//  WeeklyHabitRowView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

struct WeeklyHabitRowView: View {
    let habit: Habit
    let today: Date
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    private var weekDays: [(date: Date, isCompleted: Bool, isToday: Bool)] {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        var days: [(date: Date, isCompleted: Bool, isToday: Bool)] = []
        
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) {
                let dayStart = calendar.startOfDay(for: date)
                let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
                
                let isCompleted = (habit.completions ?? []).contains { completion in
                    completion.status == .completed &&
                    completion.date >= dayStart &&
                    completion.date < dayEnd
                }
                
                let isToday = calendar.isDate(date, inSameDayAs: today)
                let isScheduled = habit.isScheduledForDate(date)
                
                if isScheduled {
                    days.append((date: date, isCompleted: isCompleted, isToday: isToday))
                }
            }
        }
        
        return days
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Habit header
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(habit.swiftUIColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: habit.icon)
                        .foregroundColor(habit.swiftUIColor)
                        .font(.title3)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("fsadfasdfs")
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    
                    if let description = habit.habitDescription {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .lineLimit(1)
                    }
                }
                
                Spacer()
            }
            
            // Week days
            HStack(spacing: 8) {
                ForEach(weekDays.indices, id: \.self) { index in
                    let dayInfo = weekDays[index]
                    let dayName = dayNameFormatter.string(from: dayInfo.date)
                    
                    VStack(spacing: 6) {
                        Text(dayName)
                            .font(.caption2)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                        
                        Button(action: {
                            toggleCompletion(for: dayInfo.date)
                        }) {
                            ZStack {
                                Circle()
                                    .fill(dayInfo.isCompleted ? habit.swiftUIColor : (dayInfo.isToday ? habit.swiftUIColor.opacity(0.2) : Color.secondaryBorderLight.opacity(0.3)))
                                    .frame(width: 36, height: 36)
                                
                                if dayInfo.isCompleted {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.white)
                                        .font(.caption)
                                        .fontWeight(.bold)
                                } else if dayInfo.isToday {
                                    Text("\(dayNumberFormatter.string(from: dayInfo.date))")
                                        .foregroundColor(habit.swiftUIColor)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                } else {
                                    Text("\(dayNumberFormatter.string(from: dayInfo.date))")
                                        .foregroundColor(Color.textSecondary(for: colorScheme))
                                        .font(.caption2)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 8)
        .listRowBackground(
            colorScheme == .light ? Color.lightBackground : Color.darkBackground
        )
    }
    
    private var dayNameFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }
    
    private var dayNumberFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }
    
    private func toggleCompletion(for date: Date) {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        let existingCompletion = (habit.completions ?? []).first { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
        
        if let completion = existingCompletion {
            // Remove completion
            habit.completions?.removeAll { $0.id == completion.id }
            habit.totalCompletions = max(0, habit.totalCompletions - 1)
            habit.totalAttempts = max(0, habit.totalAttempts - 1)
        } else {
            // Add completion
            let completion = HabitCompletion(
                habit: habit,
                date: date,
                value: habit.type == .boolean ? 1 : habit.targetValue,
                status: .completed,
                notes: nil,
                mood: nil
            )
            habit.completions?.append(completion)
            habit.totalCompletions += 1
            habit.totalAttempts += 1
            if date >= dayStart && date < dayEnd && calendar.isDate(date, inSameDayAs: Date()) {
                habit.lastCompletedDate = Date()
            }
        }
        
        habit.updateStreak()
        try? modelContext.save()
    }
}

#Preview{
    let habit = Habit(
        name: "Family Dinner",
        habitDescription: "Family dinner without distractions",
        category: .social,
        frequency: .weekly,
        type: .boolean,
        targetValue: 1,
        unit: nil,
        colorHex: "#EF476F",
        icon: "fork.knife",
        startDate: Date().addingTimeInterval(-90 * 24 * 60 * 60)
    )

    WeeklyHabitRowView(habit: habit, today: Date.now)
}
