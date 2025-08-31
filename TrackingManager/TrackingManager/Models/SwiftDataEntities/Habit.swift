////
////  Habit.swift
////  TrackingManager
////
////  Created by Cuneyt Yildirim on 2025-08-28.
////
////
//
import Foundation
import SwiftData

// MARK: - Main Habit Model
@Model final class Habit {
    var id: UUID
    var title: String
    var icon: String
    var type: HabitType
    var note: String?
    var color: String
    var status: HabitStatus
    var totalCompletions: Int
    var startDate: Date
    var endDate: Date?
    var createdAt: Date
    var updatedAt: Date?
    var repeatFrequency: RepeatingFrequency
    var category: GoalCategory
    var priority: HabitPriority
    var timeOfDay: TimeOfDays
    var statusString: String
    // Relationships - DECLARE THESE BEFORE INITIALIZER ✅
    @Relationship(deleteRule: .cascade)
    var reminders: [ReminderHabit]

    @Relationship(deleteRule: .cascade)
    var schedules: [ScheduleHabit]

    @Relationship(deleteRule: .cascade)
    var completedHabits: [CompletedHabit]

    @Relationship(deleteRule: .cascade)
    var activatedHabits: [HabitSession]

    @Relationship(deleteRule: .cascade)
    var skippedHabits: [SkippedHabit]

    @Relationship(deleteRule: .cascade)
    var dailyStatuses: [DailyHabitStatus]

    @Relationship(deleteRule: .nullify)
    var categoryModel: HabitCategory?

    @Relationship(deleteRule: .cascade)
    var goals: [HabitGoal]

    // Computed properties
    var currentStreak: Int {
        calculateCurrentStreak()
    }

    var longestStreak: Int {
        calculateLongestStreak()
    }
  
    init(
        id: UUID = UUID(),
        title: String,
        icon: String,
        type: HabitType = .regular,
        note: String? = nil,
        color: String,
        status: HabitStatus = .notActive,  // HabitStatus.notActive.name,
        startDate: Date = Date(),
        endDate: Date? = nil,
        repeatFrequency: RepeatingFrequency,  //RepeatingFrequency.daily.name,
        category: GoalCategory = .education,
        priority: HabitPriority = .medium,
        timeOfDay: TimeOfDays = .all
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.type = type
        self.note = note
        self.color = color
        self.status = status
        self.totalCompletions = 0
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = Date()
        self.updatedAt = nil
        self.repeatFrequency = repeatFrequency
        self.category = category
        self.priority = priority
        self.timeOfDay = timeOfDay
        // Initialize relationships with empty arrays
        self.reminders = []
        self.schedules = []
        self.activatedHabits = []
        self.completedHabits = []
        self.skippedHabits = []
        self.dailyStatuses = []
        self.categoryModel = nil
        self.goals = []
        self.statusString = status.rawValue
    }

    // MARK: - Helper Methods
    private func calculateCurrentStreak() -> Int {
        let sortedStatuses = dailyStatuses.sorted { $0.date > $1.date }
        var streak = 0

        for status in sortedStatuses {
            if status.status == .completed {
                streak += 1
            } else if status.status == .skipped {
                break
            }
        }

        return streak
    }

    private func calculateLongestStreak() -> Int {
        let sortedStatuses = dailyStatuses.sorted { $0.date < $1.date }
        var longestStreak = 0
        var currentStreak = 0

        for status in sortedStatuses {
            if status.status == .completed {
                currentStreak += 1
                longestStreak = max(longestStreak, currentStreak)
            } else if status.status == .skipped {
                currentStreak = 0
            }
        }

        return longestStreak
    }

}

// MARK: - Extensions to Main Habit Model
extension Habit {
    func markAsActive() {
        self.status = .active
        let activating = HabitSession(
            startTime: Date()
        )
        self.activatedHabits.append(activating)
    }
    func fetchNotActivatedHabits(context: ModelContext) -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { habit in
                habit.status.rawValue == "notactive"
            },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        
        do {
            return try context.fetch(descriptor)
        } catch {
            print("Failed to fetch not activated habits: \(error)")
            return []
        }
    }
    func getCompletionRate(for period: DateInterval) -> Double {
        let calendar = Calendar.current
        let totalDays =
            calendar.dateComponents([.day], from: period.start, to: period.end)
            .day ?? 0

        let completedDays = dailyStatuses.filter { status in
            status.status == .completed && period.contains(status.date)
        }.count

        guard totalDays > 0 else { return 0 }
        return Double(completedDays) / Double(totalDays)
    }

    func getScheduledDays() -> [String] {
        return schedules.flatMap { $0.selectedDays }.removingDuplicates()
    }

    func isScheduledForToday() -> Bool {
        let today = Date()
        return schedules.contains { $0.isScheduledFor(date: today) }
    }

    func getNextScheduledDate() -> Date? {
        let calendar = Calendar.current
        let today = Date()

        // Check next 14 days for the next scheduled occurrence
        for i in 1...14 {
            if let futureDate = calendar.date(
                byAdding: .day,
                value: i,
                to: today
            ) {
                if schedules.contains(where: {
                    $0.isScheduledFor(date: futureDate)
                }) {
                    return futureDate
                }
            }
        }

        return nil
    }
}
//// MARK: - Main Habit Model
//@Model final class Habit {
//    var id: UUID
//    var title: String
//    var icon: String
//    var type: String
//    var note: String?
//    var color: String
//    var isActive: Bool
//    var totalCompletions: Int
//    var startDate: Date
//    var endDate: Date?
//    var createdAt: Date
//    var updatedAt: Date?
//    var repeatFrequency: String
//    var category: String?
//    var priority: String
//    var isAllDay: Bool
//
//    // Relationships
//    @Relationship(inverse: \ReminderHabit.habit)
//    var reminders: [ReminderHabit]
//
//    @Relationship(inverse: \ScheduleHabit.habit)
//    var schedules: [ScheduleHabit]
//
//    @Relationship(inverse: \CompletedHabit.habit)
//    var completedHabits: [CompletedHabit]
//
//    @Relationship(inverse: \SkippedHabit.habit)
//    var skippedHabits: [SkippedHabit]
//
//    @Relationship(inverse: \DailyHabitStatus.habit)
//    var dailyStatuses: [DailyHabitStatus]
//
//    @Relationship(deleteRule: .nullify)
//    var categoryModel: HabitCategory?
//
//    @Relationship(inverse: \HabitGoal.habit)
//    var goals: [HabitGoal]
//
//    // Computed properties
//    var currentStreak: Int {
//        calculateCurrentStreak()
//    }
//
//    var longestStreak: Int {
//        calculateLongestStreak()
//    }
//
//    init(
//        id: UUID = UUID(),
//        title: String,
//        icon: String,
//        type: String = "regular",
//        note: String? = nil,
//        color: String,
//        isActive: Bool = true,
//        startDate: Date = Date(),
//        endDate: Date? = nil,
//        repeatFrequency: String = "daily",
//        category: String?,
//        priority: String = "medium",
//        isAllDay: Bool = false
//    ) {
//        self.id = id
//        self.title = title
//        self.icon = icon
//        self.type = type
//        self.note = note
//        self.color = color
//        self.isActive = isActive
//        self.totalCompletions = 0
//        self.startDate = startDate
//        self.endDate = endDate
//        self.createdAt = Date()
//        self.updatedAt = nil
//        self.repeatFrequency = repeatFrequency
//        self.category = category
//        self.priority = priority
//        self.isAllDay = isAllDay
//        self.reminders = []
//        self.schedules = []
//        self.completedHabits = []
//        self.skippedHabits = []
//        self.dailyStatuses = []
//    }
//
//
//    // MARK: - Helper Methods
//    private func calculateCurrentStreak() -> Int {
//        let sortedStatuses = dailyStatuses.sorted { $0.date > $1.date }
//        var streak = 0
//
//        for status in sortedStatuses {
//            if status.status == .completed {
//                streak += 1
//            } else if status.status == .skipped {
//                break
//            }
//        }
//
//        return streak
//    }
//
//    private func calculateLongestStreak() -> Int {
//        let sortedStatuses = dailyStatuses.sorted { $0.date < $1.date }
//        var longestStreak = 0
//        var currentStreak = 0
//
//        for status in sortedStatuses {
//            if status.status == .completed {
//                currentStreak += 1
//                longestStreak = max(longestStreak, currentStreak)
//            } else if status.status == .skipped {
//                currentStreak = 0
//            }
//        }
//
//        return longestStreak
//    }
//
//    func getStatusForDate(_ date: Date) -> HabitStatus {
//        let calendar = Calendar.current
//        return dailyStatuses.first {
//            calendar.isDate($0.date, inSameDayAs: date)
//        }?.status ?? .paused
//    }
//
//    func markCompleted(on date: Date = Date(), notes: String? = nil) {
//        updateStatus(to: .completed, on: date)
//
//        // Create completion record
//        let completion = CompletedHabit(
//            completedDate: date,
//            notes: notes,
//            habit: self
//        )
//        completedHabits.append(completion)
//
//        totalCompletions += 1
//        updatedAt = Date()
//    }
//
//    func markSkipped(on date: Date = Date(), reason: String? = nil) {
//        updateStatus(to: .skipped, on: date)
//
//        // Create skip record
//        let skip = SkippedHabit(
//            skippedDate: date,
//            reason: reason,
//            habit: self
//        )
//        skippedHabits.append(skip)
//
//        updatedAt = Date()
//    }
//
//    private func updateStatus(to status: HabitStatus, on date: Date) {
//        let calendar = Calendar.current
//
//        // Find existing status for the date or create new one
//        if let existingStatus = dailyStatuses.first(where: {
//            calendar.isDate($0.date, inSameDayAs: date)
//        }) {
//            existingStatus.status = status
//            existingStatus.updatedAt = Date()
//        } else {
//            let newStatus = DailyHabitStatus(
//                date: date,
//                status: status,
//                habit: self
//            )
//            dailyStatuses.append(newStatus)
//        }
//    }
//}
//
//
//// MARK: - Extensions to Main Habit Model
//extension Habit {
//
//    func getCompletionRate(for period: DateInterval) -> Double {
//        let calendar = Calendar.current
//        let totalDays = calendar.dateComponents([.day], from: period.start, to: period.end).day ?? 0
//
//        let completedDays = dailyStatuses.filter { status in
//            status.status == .completed && period.contains(status.date)
//        }.count
//
//        guard totalDays > 0 else { return 0 }
//        return Double(completedDays) / Double(totalDays)
//    }
//
//    func getScheduledDays() -> [Weekdays] {
//        return schedules.flatMap { $0.selectedDays }.removingDuplicates()
//    }
//
//    func isScheduledForToday() -> Bool {
//        let today = Date()
//        return schedules.contains { $0.isScheduledFor(date: today) }
//    }
//
//    func getNextScheduledDate() -> Date? {
//        let calendar = Calendar.current
//        let today = Date()
//
//        // Check next 14 days for the next scheduled occurrence
//        for i in 1...14 {
//            if let futureDate = calendar.date(byAdding: .day, value: i, to: today) {
//                if schedules.contains(where: { $0.isScheduledFor(date: futureDate) }) {
//                    return futureDate
//                }
//            }
//        }
//
//        return nil
//    }
//}
//
//// MARK: - Array Extension for Removing Duplicates
extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
////@Model final class Habit {
////    var id: UUID
////    var title: String
////    var icon: String
////    var type: String
////    var note: String?
////    var color: String
////    var isActive: Bool
////    var totalTasks: Int16? = 0
////    var startDate: Date
////    var endDate: Date?
////    var createdAt: Date = Date()
////    var updatedAt: Date?
////    var repeatFrequency: String?
////    var category: String?
////    var priority: String?
////    var isAllDay: Bool
////
////    // Relationships
////    @Relationship(inverse: \ReminderHabit.habit)
////    var reminder: ReminderHabit?
////
////    @Relationship(inverse: \ScheduleHabit.habit)
////    var schedule: ScheduleHabit?
////
////    @Relationship(inverse: \CompletedHabit.habit)
////    var completedHabits: [CompletedHabit]?
////
////    @Relationship(inverse: \SkippedHabit.habit)
////    var skippedHabits: [SkippedHabit]?
////
////    @Relationship(inverse: \DailyHabitStatus.habit)
////    var dailyStatuses: [DailyHabitStatus]?
////
////    init(
////        id: UUID = UUID(),
////        title: String,
////        icon: String,
////        type: String,
////        note: String? = nil,
////        color: String,
////        isActive: Bool = true,
////        totalTasks: Int16? = 0,
////        startDate: Date,
////        endDate: Date? = nil,
////        repeatFrequency: String? = nil,
////        category: String? = nil,
////        priority: String? = nil,
////        isAllDay: Bool = false
////    ) {
////        self.id = id
////        self.title = title
////        self.icon = icon
////        self.type = type
////        self.note = note
////        self.color = color
////        self.isActive = isActive
////        self.totalTasks = totalTasks
////        self.startDate = startDate
////        self.endDate = endDate
////        self.createdAt = Date()
////        self.repeatFrequency = repeatFrequency
////        self.category = category
////        self.priority = priority
////        self.isAllDay = isAllDay
////    }
////}
