//
//  HabitCompletion.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class HabitActivation {
    var id: UUID
    var date: Date
    var value: Int
    var status: ActivationStatus
    var notes: String?
    var createdAt: Date
    var duration: TimeInterval  // In seconds
    var mood: Int?  // 1-5 scale
    var location: String?
    var weather: String?

    // Relationship
    var habit: Habit?

    init(
        habit: Habit,
        date: Date = Date(),
        value: Int = 1,
        status: ActivationStatus = .notstarted,
        notes: String? = nil,
        duration: TimeInterval = 0,
        mood: Int? = nil
    ) {
        self.id = UUID()
        self.habit = habit
        self.date = date
        self.value = value
        self.status = status
        self.notes = notes
        self.createdAt = Date()
        self.duration = duration
        self.mood = mood
        self.location = nil
        self.weather = nil
    }

}

extension HabitActivation {
    var completionPercentage: Double {
        guard let habit = habit, habit.targetValue > 0 else { return 0 }
        return min(Double(value) / Double(habit.targetValue), 1.0) * 100
    }

    var isPartialCompletion: Bool {
        guard let habit = habit else { return false }
        return value > 0 && value < habit.targetValue
    }

    var displayValue: String {
        guard let habit = habit else { return "\(value)" }
//TODO: Add more message here
        switch habit.type {
        case .boolean:
            return status == .activated ? "Yes" : "No"
        case .numeric:
            if let unit = habit.unit {
                return "\(value) \(unit)"
            }
            return "\(value)"
        case .duration:
            return formatDuration(TimeInterval(value))
        case .checklist:
            return "\(value)/\(habit.targetValue)"
        case .periodic, .streak:
            return "N/A"
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

extension HabitActivation {
    static func completionsForDate(_ date: Date) -> Predicate<HabitCompletion> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay =
            calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? date

        return #Predicate<HabitCompletion> { completion in
            completion.date >= startOfDay && completion.date < endOfDay
        }
    }

    static func completionsForDateRange(_ startDate: Date, _ endDate: Date)
        -> Predicate<HabitCompletion>
    {
        #Predicate<HabitCompletion> { completion in
            completion.date >= startDate && completion.date <= endDate
        }
    }

    static func completedCompletions() -> Predicate<HabitCompletion> {
        #Predicate<HabitCompletion> { completion in
            completion.status.rawValue == "completed"
        }
    }
}
