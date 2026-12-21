//
//  Utils.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import Foundation
import SwiftData

// MARK: - Period Date Utilities

enum ReportViewUtils {
    /// Get date interval for a given time period
    static func getPeriodDates(for period: ReportScreen.TimePeriod, date: Date = Date()) -> DateInterval {
        let calendar = Calendar.current
        
        switch period {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: date) ?? DateInterval(start: date, end: date)
        case .month:
            return calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, end: date)
        case .year:
            return calendar.dateInterval(of: .year, for: date) ?? DateInterval(start: date, end: date)
        }
    }
    
    /// Get date interval for a specific month
    static func getMonthInterval(for date: Date) -> DateInterval {
        let calendar = Calendar.current
        return calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, end: date)
    }
}


// MARK: - Habit Utilities

enum HabitUtils {
    /// Get abbreviation for a habit name
    static func getHabitAbbreviation(_ habit: Habit) -> String {
        let words = habit.name.split(separator: " ")
        if words.count >= 2 {
            return String(words[0].prefix(1)) + String(words[1].prefix(1))
        } else {
            return String(habit.name.prefix(3)).capitalized
        }
    }
    /// Check if a habit is completed on a specific date
    /// - For boolean habits: checks if completion status is .completed
    /// - For duration habits: checks the day's logged minutes reached the target
    /// - For quantifiable habits (glasses, steps, pages): checks if completion value >= targetValue
    static func isCompleted(habit: Habit, date: Date, calendar: Calendar = Calendar.current) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!

        // For boolean habits, just check for completed status
        if habit.type == .boolean {
            return (habit.completions ?? []).contains { completion in
                completion.status == .completed &&
                completion.date >= dayStart &&
                completion.date < dayEnd
            }
        }

        // Timed habits: the day's own minutes (per day, not a running total)
        if habit.type == .duration {
            return HabitActions.isDone(habit, on: date)
        }

        // For other quantifiable habits (numeric, periodic with units like glasses, steps, pages)
        // Check if the completion value has reached the target
        if let completion = (habit.completions ?? []).first(where: {
            $0.date >= dayStart && $0.date < dayEnd
        }) {
            return completion.value >= habit.targetValue
        }

        return false
    }

    /// Check if a habit is completed in a week (for year view)
    static func isCompletedInWeek(habit: Habit, weekStart: Date, calendar: Calendar = Calendar.current) -> Bool {
        let dayStart = calendar.startOfDay(for: weekStart)
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: dayStart) ?? dayStart
        
        return (habit.completions ?? []).contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < weekEnd
        }
    }

    /// Get completion stats for a habit in a given period
    static func getCompletionStats(
        for habit: Habit,
        period: DateInterval,
        calendar: Calendar = Calendar.current
    ) -> (completed: Int, expected: Int, rate: Double) {
        let expected = habit.getExpectedCompletions(for: period)
        let completed = (habit.completions ?? []).filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        
        return (completed, expected, rate)
    }
}

// MARK: - Date Formatting Utilities

enum DateUtils {
    /// Format day label for calendar views
    static func formatDayLabel(_ date: Date, period: ReportScreen.TimePeriod, calendar: Calendar = Calendar.current) -> String {
        if period == .year {
            // For year view, show week number
            let weekOfYear = calendar.component(.weekOfYear, from: date)
            return "\(weekOfYear)"
        } else {
            let day = calendar.component(.day, from: date)
            return "\(day)"
        }
    }
    
    /// Get days in a month
    static func daysInMonth(for date: Date, calendar: Calendar = Calendar.current) -> [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: date) else { return [] }
        var days: [Date] = []
        var currentDate = interval.start
        
        while currentDate < interval.end {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    /// Get week days (7 days) for a given week
    static func weekDays(for date: Date, calendar: Calendar = Calendar.current) -> [Date] {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: date) else { return [] }
        var days: [Date] = []
        var currentDate = interval.start
        
        for _ in 0..<7 {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
}
