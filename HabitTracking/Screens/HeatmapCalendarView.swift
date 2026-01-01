//
//  HeatmapCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct HeatmapCalendarView: View {
    let habits: [Habit]
    let period: ReportView.TimePeriod
    @Environment(\.colorScheme) private var colorScheme
    
    private let calendar = Calendar.current
    
    private var daysToShow: [Date] {
        let now = Date()
        var days: [Date] = []
        
        switch period {
        case .week:
            // Last 7 days
            for dayOffset in -6...0 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                    days.append(date)
                }
            }
        case .month:
            // Last 30 days
            for dayOffset in -29...0 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                    days.append(date)
                }
            }
        case .year:
            // Last 52 weeks (each week represented by Monday)
            let now = Date()
            var currentDate = calendar.date(byAdding: .weekOfYear, value: -51, to: now) ?? now
            
            // Find the Monday of that week
            let weekday = calendar.component(.weekday, from: currentDate)
            let daysToMonday = (weekday == 1 ? 0 : weekday - 2) % 7
            currentDate = calendar.date(byAdding: .day, value: -daysToMonday, to: currentDate) ?? currentDate
            
            for weekOffset in 0..<52 {
                if let weekStart = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: currentDate) {
                    days.append(weekStart)
                }
            }
        }
        
        return days
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd: Date
        
        if period == .year {
            // For year view, check the whole week
            dayEnd = calendar.date(byAdding: .day, value: 7, to: dayStart) ?? dayStart
        } else {
            dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart
        }
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    private func getHabitAbbreviation(_ habit: Habit) -> String {
        let words = habit.name.split(separator: " ")
        if words.count >= 2 {
            return String(words[0].prefix(1)) + String(words[1].prefix(1))
        } else {
            return String(habit.name.prefix(3)).capitalized
        }
    }
    
    private func formatDayLabel(_ date: Date) -> String {
        if period == .year {
            // For year view, show week number
            let weekOfYear = calendar.component(.weekOfYear, from: date)
            return "W\(weekOfYear)"
        } else {
            let day = calendar.component(.day, from: date)
            return "\(day)"
        }
    }
    
    var body: some View {
        let _ = {
            let activeHabits = habits.filter { $0.status == .active }
            let completedHabits = habits.filter { !$0.completions.isEmpty }
            print("🔍 HeatmapCalendarView Debug:")
            print("  📊 Total habits received: \(habits.count)")
            print("  ✅ Active habits: \(activeHabits.count)")
            print("  ✔️ Habits with completions: \(completedHabits.count)")
            print("  📅 Period: \(period)")
            habits.forEach { habit in
                let completionCount = habit.completions.filter { $0.status == .completed }.count
                print("    - \(habit.name): status=\(habit.status), completions=\(completionCount)")
            }
        }()
        
        if habits.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "calendar.badge.exclamationmark")
                    .font(.system(size: 48))
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                Text("No active habits")
                    .font(.headline)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    // Day column
                    VStack(spacing: 2) {
                        Text(period == .year ? "Week" : "Day")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .frame(width: 30, height: 24)
                            .padding(.bottom, 4)
                        
                        ForEach(daysToShow, id: \.self) { date in
                            let isToday = period != .year && calendar.isDate(date, inSameDayAs: Date())
                            let label = formatDayLabel(date)
                            
                            Text(label)
                                .font(.caption2)
                                .fontWeight(isToday ? .bold : .regular)
                                .foregroundColor(isToday ? .blue : Color.textPrimary(for: colorScheme))
                                .frame(width: 30, height: 10)
                        }
                    }
                    .padding(.trailing, 8)
                    
                    // Habit columns
                    ForEach(habits, id: \.id) { habit in
                        VStack(spacing: 2) {
                            // Habit header
                            VStack(spacing: 2) {
                                Image(systemName: habit.icon)
                                    .font(.caption)
                                    .foregroundColor(habit.swiftUIColor)
                                    .frame(height: 12)
                                
                                Text(getHabitAbbreviation(habit))
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .foregroundColor(Color.textSecondary(for: colorScheme))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .frame(width: 30, height: 24)
                            .padding(.bottom, 4)
                            
                            // Completion squares
                            ForEach(daysToShow, id: \.self) { date in
                                let completed = isCompleted(habit: habit, date: date)
                                let isToday = period != .year && calendar.isDate(date, inSameDayAs: Date())
                                
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(completed ? habit.swiftUIColor : Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.15))
                                    .frame(width: 10, height: 10)
                                    .overlay(
                                        Group {
                                            if isToday && !completed {
                                                RoundedRectangle(cornerRadius: 2)
                                                    .stroke(habit.swiftUIColor.opacity(0.5), lineWidth: 1)
                                            }
                                        }
                                    )
                            }
                        }
                        .padding(.trailing, 4)
                    }
                }
                .padding()
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.backgroundPrimary(for: colorScheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.primaryBorderLight.opacity(0.2), lineWidth: 1)
            )
            .padding(.horizontal)
        }
    }
}

