//
//  Habit.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftData
import SwiftUI

@Model
final class Habit {
    var id: UUID
    var name: String
    var habitDescription: String?
    var category: HabitCategory
    var frequency: HabitFrequency
    var status: HabitStatus
    var type: HabitType

    // Target and measurement
    var targetValue: Int
    var unit: String?
    var isQuantifiable: Bool

    // Scheduling
    var reminderTime: Date?
    var isReminderEnabled: Bool
    var customFrequencyDays: [WeekDay]?  // For custom frequency
    var monthlyDay: Int?  // For monthly habits (1-31)

    // Visual customization
    var colorHex: String
    var icon: String

    // Metadata
    var createdAt: Date
    var updatedAt: Date
    var startDate: Date
    var endDate: Date?
    var notes: String?
    var lastCompletedDate: Date?

    // Statistics
    var currentStreak: Int
    var longestStreak: Int
    var totalCompletions: Int
    var totalAttempts: Int
 

    // Relationships
    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
    var completions: [HabitCompletion]
    
  @Relationship(deleteRule: .cascade, inverse: \HabitActivation.habit)
    var activations: [HabitActivation]
    
    @Relationship(deleteRule: .cascade, inverse: \HabitSkipping.habit)
      var skipping: [HabitSkipping]

    @Relationship(deleteRule: .cascade, inverse: \HabitReminder.habit)
    var reminders: [HabitReminder]

    @Relationship(deleteRule: .cascade, inverse: \HabitMilestone.habit)
    var milestones: [HabitMilestone]

    @Relationship(deleteRule: .cascade, inverse: \HabitTag.habits)
    var tags: [HabitTag]

    init(
        name: String,
        habitDescription: String? = nil,
        category: HabitCategory = .other,
        frequency: HabitFrequency = .daily,
        type: HabitType = .boolean,
        targetValue: Int = 1,
        unit: String? = nil,
        colorHex: String = "#007AFF",
        icon: String = "checkmark.circle.fill",
        startDate: Date = Date()
    ) {
        self.id = UUID()
        self.name = name
        self.habitDescription = habitDescription
        self.category = category
        self.frequency = frequency
        self.status = .disactive
        self.type = type
        self.targetValue = targetValue
        self.unit = unit
        self.isQuantifiable = type != .boolean
        self.reminderTime = nil
        self.isReminderEnabled = false
        self.customFrequencyDays = nil
        self.monthlyDay = nil
        self.colorHex = colorHex
        self.icon = icon
        self.createdAt = Date()
        self.updatedAt = Date()
        self.startDate = startDate
        self.endDate = nil
        self.notes = nil
        self.currentStreak = 0
        self.longestStreak = 0
        self.totalCompletions = 0
        self.totalAttempts = 0
        self.completions = []
        self.activations = []
        self.skipping = []
        self.reminders = []
        self.milestones = []
        self.tags = []

    }

    // Helper method to check if habit is due today
    func isDueToday(weekday: Int, dayOfMonth: Int) -> Bool {
        guard status == .active else { return false }

        switch frequency {
        case .daily:
            return true
        case .weekly:
            if let customDays = customFrequencyDays {
                let currentWeekDay = WeekDay(rawValue: weekday)
                return customDays.contains { $0 == currentWeekDay }
            }
            return false
        case .monthly:
            return monthlyDay == dayOfMonth
        case .custom:
            // Handle custom frequency logic here
            return false
        }
    }
}
// MARK: - Extensions and Computed Properties

extension Habit {
    var swiftUIColor: Color {
        Color(hex: colorHex) ?? category.color
    }

        var completionRate: Double {
            guard totalAttempts > 0 else { return 0.0 }
            return Double(totalCompletions) / Double(totalAttempts)
        }

    var recentCompletions: [HabitCompletion] {
        completions
            .sorted { $0.date > $1.date }
            .prefix(30)
            .map { $0 }
    }

    var todaysCompletion: HabitCompletion? {
        let today = Calendar.current.startOfDay(for: Date())
        return completions.first { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: today)
        }
    }

    var todaysActivation: HabitActivation? {
        let today = Calendar.current.startOfDay(for: Date())
        return activations.first { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: today)
        }
    }

    var isCompletedToday: Bool {
        todaysCompletion?.status == .completed
    }
    var isStartedToday: Bool {
        todaysActivation?.status == .activated
    }

    var nextDueDate: Date? {
        let calendar = Calendar.current
        let now = Date()

        switch frequency {
        case .daily:
            return calendar.startOfDay(for: now)
        case .weekly:
            guard let customDays = customFrequencyDays, !customDays.isEmpty
            else {
                return calendar.dateInterval(of: .weekOfYear, for: now)?.start
            }
            // Find next occurrence of any custom day
            for i in 0..<7 {
                if let futureDate = calendar.date(
                    byAdding: .day,
                    value: i,
                    to: now
                ) {
                    let weekday = calendar.component(.weekday, from: futureDate)
                    if customDays.contains(
                        WeekDay(rawValue: weekday) ?? .sunday
                    ) {
                        return calendar.startOfDay(for: futureDate)
                    }
                }
            }
            return nil
        case .monthly:
            let targetDay = monthlyDay ?? 1
            let currentMonth = calendar.dateInterval(of: .month, for: now)
            if let monthStart = currentMonth?.start,
                let targetDate = calendar.date(
                    byAdding: .day,
                    value: targetDay - 1,
                    to: monthStart
                ),
                targetDate >= now
            {
                return targetDate
            } else {
                // Next month
                if let nextMonth = calendar.date(
                    byAdding: .month,
                    value: 1,
                    to: now
                ),
                    let nextMonthStart = calendar.dateInterval(
                        of: .month,
                        for: nextMonth
                    )?.start
                {
                    return calendar.date(
                        byAdding: .day,
                        value: targetDay - 1,
                        to: nextMonthStart
                    )
                }
            }
            return nil
        case .custom:
            return nil  // Handle custom logic elsewhere
        }
    }

    func updateStreak() {
        let sortedCompletions =
            completions
            .filter { $0.status == .completed }
            .sorted { $0.date > $1.date }

        var streak = 0
        let calendar = Calendar.current
        var currentDate = Date()

        for completion in sortedCompletions {
            if calendar.isDate(completion.date, inSameDayAs: currentDate)
                || calendar.isDate(
                    completion.date,
                    inSameDayAs: calendar.date(
                        byAdding: .day,
                        value: -1,
                        to: currentDate
                    ) ?? currentDate
                )
            {
                streak += 1
                currentDate =
                    calendar.date(byAdding: .day, value: -1, to: currentDate)
                    ?? currentDate
            } else {
                break
            }
        }

        currentStreak = streak
        longestStreak = max(longestStreak, streak)
        updatedAt = Date()
    }

    func getCompletionStatus(for date: Date) -> CompletionStatus? {
        let calendar = Calendar.current
        return completions.first { completion in
            calendar.isDate(completion.date, inSameDayAs: date)
        }?.status
    }

    func getProgress(for period: DateInterval) -> Double {
        let relevantCompletions = completions.filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }

        let expectedCompletions = getExpectedCompletions(for: period)
        guard expectedCompletions > 0 else { return 0.0 }

        return Double(relevantCompletions.count) / Double(expectedCompletions)
    }

    func getExpectedCompletions(for period: DateInterval) -> Int {
        let calendar = Calendar.current
        let days =
            calendar.dateComponents([.day], from: period.start, to: period.end)
            .day ?? 0

        switch frequency {
        case .daily:
            return days
        case .weekly:
            return days / 7
        case .monthly:
            let months =
                calendar.dateComponents(
                    [.month],
                    from: period.start,
                    to: period.end
                ).month ?? 0
            return months
        case .custom:
            guard let customDays = customFrequencyDays else { return 0 }
            var count = 0
            var currentDate = period.start

            while currentDate <= period.end {
                let weekday = calendar.component(.weekday, from: currentDate)
                if customDays.contains(WeekDay(rawValue: weekday) ?? .sunday) {
                    count += 1
                }
                currentDate =
                    calendar.date(byAdding: .day, value: 1, to: currentDate)
                    ?? currentDate
            }
            return count
        }
    }

  

    func skipToday() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // Check if already has a completion for today
        guard
            completions.first(where: {
                calendar.isDate($0.date, inSameDayAs: today)
            }) == nil
        else {
            return
        }

        let completion = HabitCompletion(
            habit: self,
            date: Date(),
            value: 0,
            status: .skipped
        )

        completions.append(completion)
        totalAttempts += 1
        updatedAt = Date()
    }
    func completeToday(
        value: Int? = nil,
        notes: String? = nil,
        mood: Int? = nil
    ) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // Remove any existing completion for today
        completions.removeAll { calendar.isDate($0.date, inSameDayAs: today) }

        let completionValue = value ?? (type == .boolean ? 1 : targetValue)
        let status: CompletionStatus =
            completionValue >= targetValue ? .completed : .partial

        let completion = HabitCompletion(
            habit: self,
            date: Date(),
            value: completionValue,
            status: status,
            notes: notes,
            mood: mood
        )

        completions.append(completion)

        if status == .completed {
            totalCompletions += 1
            lastCompletedDate = Date()
        }
        totalAttempts += 1

        updateStreak()
        updatedAt = Date()
    }
}

extension Habit {
    static var sampleHabits: [Habit] {
        [
            Habit(
                name: "Drink Water",
                habitDescription: "Stay hydrated throughout the day",
                category: .health,
                frequency: .daily,
                type: .numeric,
                targetValue: 8,
                unit: "glasses",
                colorHex: "#007AFF",
                icon: "drop.fill"
            ),
            Habit(
                name: "Exercise",
                habitDescription: "Stay active with daily movement",
                category: .fitness,
                frequency: .daily,
                type: .duration,
                targetValue: 30,
                unit: "minutes",
                colorHex: "#FF3B30",
                icon: "figure.run"
            ),
            Habit(
                name: "Read",
                habitDescription: "Read for personal growth and enjoyment",
                category: .learning,
                frequency: .daily,
                type: .duration,
                targetValue: 20,
                unit: "minutes",
                colorHex: "#5856D6",
                icon: "book.fill"
            ),
            Habit(
                name: "Meditate",
                habitDescription: "Practice mindfulness and reduce stress",
                category: .mindfulness,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                colorHex: "#34C759",
                icon: "leaf.fill"
            ),
            Habit(
                name: "Review Finances",
                habitDescription: "Check and manage financial goals",
                category: .finance,
                frequency: .weekly,
                type: .boolean,
                targetValue: 1,
                colorHex: "#32D74B",
                icon: "chart.line.uptrend.xyaxis"
            ),
        ]
    }
}

extension Habit {
    static func activeHabits() -> Predicate<Habit> {
        #Predicate<Habit> { habit in
            habit.status.displayName == "active"
        }
    }

    static func habitsForCategory(_ category: HabitCategory) -> Predicate<Habit>
    {
        #Predicate<Habit> { habit in
            habit.category == category
        }
    }

    static func habitsForFrequency(_ frequency: HabitFrequency) -> Predicate<
        Habit
    > {
        #Predicate<Habit> { habit in
            habit.frequency == frequency
        }
    }

    static func habitsWithStreak(minimum: Int) -> Predicate<Habit> {
        #Predicate<Habit> { habit in
            habit.currentStreak >= minimum
        }
    }
}

extension Calendar {
    func startOfDay(for date: Date) -> Date {
        return self.date(bySettingHour: 0, minute: 0, second: 0, of: date)!
    }
}
