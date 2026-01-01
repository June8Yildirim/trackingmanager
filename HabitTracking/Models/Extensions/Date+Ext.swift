//
//  Date.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
import SwiftData
import SwiftUI
import Foundation



extension Date {
    func startOfWeek(
        using calendar: Calendar = Calendar.current,
        weekStartsOn: WeekDay = .monday
    ) -> Date {
        let components = calendar.dateComponents(
            [.yearForWeekOfYear, .weekOfYear],
            from: self
        )
        let startOfWeek = calendar.date(from: components) ?? self

        // Adjust for custom week start
        let currentWeekday = calendar.component(.weekday, from: startOfWeek)
        let targetWeekday = weekStartsOn.rawValue
        let dayDifference = (currentWeekday - targetWeekday + 7) % 7

        return calendar.date(
            byAdding: .day,
            value: -dayDifference,
            to: startOfWeek
        ) ?? startOfWeek
    }
    func previousMonth() -> Date {
        Calendar.current.date(byAdding: .month, value: -1, to: self)!
    }

    func nextMonth() -> Date {
        Calendar.current.date(byAdding: .month, value: 1, to: self)!
    }

    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: self)
    }
    
    func endOfWeek(
        using calendar: Calendar = Calendar.current,
        weekStartsOn: WeekDay = .monday
    ) -> Date {
        let startOfWeek = self.startOfWeek(
            using: calendar,
            weekStartsOn: weekStartsOn
        )
        return calendar.date(byAdding: .day, value: 6, to: startOfWeek) ?? self
    }

    func startOfMonth(using calendar: Calendar = Calendar.current) -> Date {
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }

    func endOfMonth(using calendar: Calendar = Calendar.current) -> Date {
        let startOfMonth = self.startOfMonth(using: calendar)
        return calendar.date(
            byAdding: DateComponents(month: 1, day: -1),
            to: startOfMonth
        ) ?? self
    }

    func daysInCurrentMonth(using calendar: Calendar = Calendar.current) -> Int
    {
        let range = calendar.range(of: .day, in: .month, for: self)
        return range?.count ?? 30
    }
}
