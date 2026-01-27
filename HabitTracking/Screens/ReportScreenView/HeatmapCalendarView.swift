//
//  HeatmapCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct HeatmapCalendarView: View {
    let habits: [Habit]
    let period: ReportScreen.TimePeriod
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
            // Current week at top, oldest week at bottom
            let now = Date()

            // Find the Monday of current week
            let currentWeekday = calendar.component(.weekday, from: now)
            let daysToCurrentMonday = (currentWeekday == 1 ? -6 : 2 - currentWeekday)
            let currentMonday = calendar.date(byAdding: .day, value: daysToCurrentMonday, to: now) ?? now

            // Build weeks from newest (current week) to oldest (51 weeks ago)
            // This puts current week at the top of the list
            for weekOffset in stride(from: 0, through: -51, by: -1) {
                if let weekStart = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: currentMonday) {
                    days.append(weekStart)
                }
            }
        }
        
        return days
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        if period == .year {
            return HabitUtils.isCompletedInWeek(habit: habit, weekStart: date, calendar: calendar)
        } else {
            return HabitUtils.isCompleted(habit: habit, date: date, calendar: calendar)
        }
    }

    /// Calculates the weekly completion rate for a habit (0.0 to 1.0)
    /// Returns the ratio of completed days to scheduled days in the week
    private func weeklyCompletionRate(habit: Habit, weekStart: Date) -> Double {
        var completedCount = 0
        var scheduledCount = 0

        for dayOffset in 0..<7 {
            guard let dayDate = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) else { continue }

            // Only count days the habit was scheduled
            if habit.isScheduledForDate(dayDate) {
                scheduledCount += 1
                if HabitUtils.isCompleted(habit: habit, date: dayDate, calendar: calendar) {
                    completedCount += 1
                }
            }
        }

        guard scheduledCount > 0 else { return 0.0 }
        return Double(completedCount) / Double(scheduledCount)
    }

    /// Maps a completion rate (0.0-1.0) to one of 7 opacity levels
    /// Level 0: 0%, Level 1: 1-14%, Level 2: 15-28%, ..., Level 6: 86-100%
    private func opacityLevel(for rate: Double) -> Double {
        if rate == 0 { return 0.0 }
        if rate < 0.15 { return 0.15 }
        if rate < 0.30 { return 0.30 }
        if rate < 0.45 { return 0.45 }
        if rate < 0.60 { return 0.60 }
        if rate < 0.75 { return 0.75 }
        if rate < 0.90 { return 0.90 }
        return 1.0
    }
    
    private func formatDayLabel(_ date: Date) -> String {
        return DateUtils.formatDayLabel(date, period: period, calendar: calendar)
    }
    
    var body: some View {
       
        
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
                            let isCurrentWeek = period == .year && calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
                            let label = formatDayLabel(date)

                            Text(label)
                                .font(.caption2)
                                .fontWeight((isToday || isCurrentWeek) ? .bold : .regular)
                                .foregroundColor((isToday || isCurrentWeek) ? .blue : Color.textPrimary(for: colorScheme))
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
                                
                                Text(HabitUtils.getHabitAbbreviation(habit))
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
                                let isToday = period != .year && calendar.isDate(date, inSameDayAs: Date())
                                let isCurrentWeek = period == .year && calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)

                                if period == .year {
                                    // Year view: use opacity based on weekly completion rate
                                    let rate = weeklyCompletionRate(habit: habit, weekStart: date)
                                    let opacity = opacityLevel(for: rate)

                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(opacity > 0 ? habit.swiftUIColor.opacity(opacity) : Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.15))
                                        .frame(width: 10, height: 10)
                                        .overlay(
                                            Group {
                                                if isCurrentWeek && opacity == 0 {
                                                    RoundedRectangle(cornerRadius: 2)
                                                        .stroke(habit.swiftUIColor.opacity(0.5), lineWidth: 1)
                                                }
                                            }
                                        )
                                } else {
                                    // Week/Month view: binary completed or not
                                    let completed = isCompleted(habit: habit, date: date)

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

