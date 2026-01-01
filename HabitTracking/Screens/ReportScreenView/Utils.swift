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
    static func getPeriodDates(for period: ReportView.TimePeriod, date: Date = Date()) -> DateInterval {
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

// MARK: - Mood Utilities

enum MoodUtils {
    /// Get mood emoji from a Double value (1.0 - 5.0)
    static func getMoodEmoji(for value: Double) -> String {
        switch value {
        case 4.5...5.0: return "😄"
        case 3.5..<4.5: return "😊"
        case 2.5..<3.5: return "😐"
        case 1.5..<2.5: return "😔"
        default: return "😢"
        }
    }
    
    /// Get mood emoji from an Int value (1 - 5)
    static func getMoodEmoji(for value: Int) -> String {
        switch value {
        case 5: return "😄"
        case 4: return "😊"
        case 3: return "😐"
        case 2: return "😔"
        default: return "😢"
        }
    }
    
    /// Get mood description from a Double value (1.0 - 5.0)
    static func getMoodDescription(for value: Double) -> String {
        switch value {
        case 4.5...5.0: return "Very Happy"
        case 3.5..<4.5: return "Happy"
        case 2.5..<3.5: return "Neutral"
        case 1.5..<2.5: return "Sad"
        default: return "Very Sad"
        }
    }
    
    /// Convert mood type to numeric value
    static func moodValue(for moodType: MoodType) -> Int {
        switch moodType {
        case .verySad: return 1
        case .sad: return 2
        case .neutral: return 3
        case .happy: return 4
        case .veryHappy: return 5
        }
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
    static func isCompleted(habit: Habit, date: Date, calendar: Calendar = Calendar.current) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    /// Check if a habit is completed in a week (for year view)
    static func isCompletedInWeek(habit: Habit, weekStart: Date, calendar: Calendar = Calendar.current) -> Bool {
        let dayStart = calendar.startOfDay(for: weekStart)
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: dayStart) ?? dayStart
        
        return habit.completions.contains { completion in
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
        let completed = habit.completions.filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        
        return (completed, expected, rate)
    }
}

// MARK: - Date Formatting Utilities

enum DateUtils {
    /// Format day label for calendar views
    static func formatDayLabel(_ date: Date, period: ReportView.TimePeriod, calendar: Calendar = Calendar.current) -> String {
        if period == .year {
            // For year view, show week number
            let weekOfYear = calendar.component(.weekOfYear, from: date)
            return "W\(weekOfYear)"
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
