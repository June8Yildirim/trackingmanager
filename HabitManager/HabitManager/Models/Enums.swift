//
//  Enums.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import Foundation
import SwiftData
import SwiftUI

// MARK: - Enums

enum HabitFrequency: String, CaseIterable, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case custom = "custom"

    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .custom: return "Custom"
        }
    }
}

enum HabitCategory: String, CaseIterable, Codable {
    case health = "health"
    case fitness = "fitness"
    case productivity = "productivity"
    case learning = "learning"
    case mindfulness = "mindfulness"
    case social = "social"
    case creativity = "creativity"
    case finance = "finance"
    case other = "other"

    var displayName: String {
        switch self {
        case .health: return "Health"
        case .fitness: return "Fitness"
        case .productivity: return "Productivity"
        case .learning: return "Learning"
        case .mindfulness: return "Mindfulness"
        case .social: return "Social"
        case .creativity: return "Creativity"
        case .finance: return "Finance"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .health: return "heart.fill"
        case .fitness: return "figure.run"
        case .productivity: return "checkmark.circle.fill"
        case .learning: return "book.fill"
        case .mindfulness: return "leaf.fill"
        case .social: return "person.2.fill"
        case .creativity: return "paintbrush.fill"
        case .finance: return "dollarsign.circle.fill"
        case .other: return "star.fill"
        }
    }

    var color: Color {
        switch self {
        case .health: return .red
        case .fitness: return .orange
        case .productivity: return .blue
        case .learning: return .purple
        case .mindfulness: return .green
        case .social: return .pink
        case .creativity: return .yellow
        case .finance: return .mint
        case .other: return .gray
        }
    }
}

enum HabitStatus: String, CaseIterable, Codable {
    case disactive = "disActive"
    case active = "active"
    case paused = "paused"
    case completed = "completed"
    case archived = "archived"

    var displayName: String {
        switch self {
        case .disactive: return "DisActive"
        case .active: return "Active"
        case .paused: return "Paused"
        case .completed: return "Completed"
        case .archived: return "Archived"
        }
    }

    var color: Color {
        switch self {
        case .active: return .green
        case .paused: return .orange
        case .completed: return .blue
        case .archived: return .purple
        case .disactive: return .gray
        }
    }
}

enum CompletionStatus: String, CaseIterable, Codable {
    case completed = "completed"
    case partial = "partial"
    case missed = "missed"
    case skipped = "skipped"

    var displayName: String {
        switch self {
        case .completed: return "Completed"
        case .partial: return "Partial"
        case .missed: return "Missed"
        case .skipped: return "Skipped"
        }
    }

    var color: Color {
        switch self {
        case .completed: return .green
        case .partial: return .orange
        case .missed: return .red
        case .skipped: return .gray
        }
    }
}

enum ActivationStatus: String, CaseIterable, Codable {
    case notstarted = "notstarted"
    case skipped = "skipped"
    case activated = "activated"

    var displayName: String {
        switch self {
        case .activated: return "Activated"
        case .notstarted: return "Not Started"
        case .skipped: return "Skipped"
        }
    }

    var color: Color {
        switch self {
        case .activated: return .green
        case .notstarted: return .gray
        case .skipped: return .purple
        }
    }
}

enum HabitType: String, CaseIterable, Codable {

    case boolean = "boolean"  // Yes/No completion
    case numeric = "numeric"  // Track a number (e.g., steps, minutes)
    case duration = "duration"  // Track time spent
    case checklist = "checklist"  // multiple subtasks
    case streak = "streak"  // consecutive days
    case periodic = "periodic"  // weekly/monthly goals
    var displayName: String {
        switch self {
        case .boolean: return "Yes/No"
        case .numeric: return "Number"
        case .duration: return "Duration"
        case .checklist: return "Checklist"
        case .streak: return "Streak"
        case .periodic: return "Periodic"
        }
    }
}

enum WeekDay: Int, CaseIterable, Codable {
    case sunday = 1
    case monday, tuesday, wednesday, thursday, friday, saturday

    var displayName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }

    var shortName: String {
        switch self {
        case .sunday: return "Sn"
        case .monday: return "Mn"
        case .tuesday: return "Tu"
        case .wednesday: return "Wd"
        case .thursday: return "Th"
        case .friday: return "Fr"
        case .saturday: return "St"
        }
    }
}

// MARK: - SwiftData Models

// MARK: - Helper Extensions

// MARK: - Sample Data and Predicates

// MARK: - Query Predicates

// MARK: - ModelContainer Configuration

extension ModelContainer {
    static var habitTrackerContainer: ModelContainer {
        let schema = Schema([
            Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
            HabitSkipping.self,
            HabitReminder.self,
            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .automatic
        )

        do {
            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}

// MARK: - Sample Data Creation

struct SampleDataManager {
    static func createSampleData(in context: ModelContext) {
        // Check if data already exists
        let habitDescriptor = FetchDescriptor<Habit>()
        if let existingHabits = try? context.fetch(habitDescriptor),
            !existingHabits.isEmpty
        {
            return  // Sample data already exists
        }

        // Create user profile
        let userProfile = UserProfile()
        userProfile.name = "John Doe"
        context.insert(userProfile)

        // Create sample habits
        let sampleHabits = Habit.sampleHabits
        for habit in sampleHabits {
            context.insert(habit)

            // Add some sample completions
            let daysBack = Int.random(in: 5...14)
            for i in 0..<daysBack {
                if Bool.random() {  // 50% chance of completion
                    let completionDate =
                        Calendar.current.date(
                            byAdding: .day,
                            value: -i,
                            to: Date()
                        ) ?? Date()
                    let completion = HabitCompletion(
                        habit: habit,
                        date: completionDate,
                        value: habit.type == .boolean
                            ? 1 : Int.random(in: 1...habit.targetValue),
                        status: .completed,
                        mood: Int.random(in: 1...5)
                    )
                    context.insert(completion)
                }
            }

            // Add a milestone
            let milestone = HabitMilestone(
                habit: habit,
                name: "First Week",
                targetValue: 7,
                milestoneDescription: "Complete habit for 7 consecutive days",
                reward: "Treat yourself to something nice!"
            )
            context.insert(milestone)
        }

        // Create sample tags
        let tags = [
            HabitTag(name: "Morning Routine", colorHex: "#FF9500"),
            HabitTag(name: "Evening Routine", colorHex: "#5856D6"),
            HabitTag(name: "Wellness", colorHex: "#34C759"),
            HabitTag(name: "Goals 2025", colorHex: "#FF2D92"),
        ]

        for tag in tags {
            context.insert(tag)
        }

        // Save context
        do {
            try context.save()
        } catch {
            print("Failed to save sample data: \(error)")
        }
    }
}

// MARK: - Data Access Helpers

@MainActor
class HabitDataManager: ObservableObject {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func createHabit(_ habit: Habit) {
        modelContext.insert(habit)
        saveContext()
    }

    func updateHabit(_ habit: Habit) {
        habit.updatedAt = Date()
        saveContext()
    }

    func deleteHabit(_ habit: Habit) {
        modelContext.delete(habit)
        saveContext()
    }

    func completeHabit(
        _ habit: Habit,
        value: Int = 1,
        notes: String? = nil,
        mood: Int? = nil
    ) {
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: value,
            status: .completed,
            notes: notes,
            mood: mood
        )
        modelContext.insert(completion)

        habit.totalCompletions += 1
        habit.totalAttempts += 1
        habit.updateStreak()

        saveContext()
    }

    func markHabitPartial(_ habit: Habit, value: Int, notes: String? = nil) {
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: value,
            status: .partial,
            notes: notes
        )
        modelContext.insert(completion)

        habit.totalAttempts += 1
        saveContext()
    }

    func skipHabit(_ habit: Habit, notes: String? = nil) {
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: 0,
            status: .skipped,
            notes: notes
        )
        modelContext.insert(completion)

        habit.totalAttempts += 1
        saveContext()
    }
    static func fetchDueHabits(
        weekday: Int,
        dayOfMonth: Int,
        context: ModelContext
    ) throws -> [Habit] {
        // First, fetch all active habits
        let activeHabitsDescriptor = FetchDescriptor<Habit>(
            predicate: #Predicate<Habit> { $0.status.rawValue == "active" },
            sortBy: [SortDescriptor(\.createdAt)]
        )

        let activeHabits = try context.fetch(activeHabitsDescriptor)

        // Then filter them based on due date (this avoids complex predicate issues)
        return activeHabits.filter { habit in
            habit.isDueToday(weekday: weekday, dayOfMonth: dayOfMonth)
        }
    }
    //    func getHabitsForToday() -> [Habit] {
    //        let today = Date()
    //        let calendar = Calendar.current
    //        let weekday = calendar.component(.weekday, from: today)
    //        let dayOfMonth = calendar.component(.day, from: today)
    //
    //        let descriptor = FetchDescriptor<Habit>(
    //            predicate: #Predicate<Habit> { habit in
    //                habit.status == .active
    //                    && (habit.frequency == .daily
    //                        || (habit.frequency == .weekly
    //                            && habit.customFrequencyDays?.contains(
    //                                WeekDay(rawValue: weekday) ?? .sunday
    //                            ) == true)
    //                        || (habit.frequency == .monthly
    //                            && habit.monthlyDay == dayOfMonth))
    //            },
    //            sortBy: [SortDescriptor(\.createdAt)]
    //        )
    //
    //        return (try? modelContext.fetch(descriptor)) ?? []
    //    }

    func getHabitsForCategory(_ category: HabitCategory) -> [Habit] {
        let descriptor = FetchDescriptor<Habit>(
            predicate: Habit.habitsForCategory(category),
            sortBy: [SortDescriptor(\.name)]
        )

        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func getCompletionStats(for habit: Habit, period: DateInterval)
        -> HabitStats
    {
        let completions = habit.completions.filter { completion in
            period.contains(completion.date)
        }

        let completed = completions.filter { $0.status == .completed }.count
        let partial = completions.filter { $0.status == .partial }.count
        let missed = completions.filter { $0.status == .missed }.count
        let skipped = completions.filter { $0.status == .skipped }.count

        let totalValue = completions.reduce(0) { $0 + $1.value }
        let averageValue =
            completions.isEmpty
            ? 0.0 : Double(totalValue) / Double(completions.count)

        let expectedDays = habit.getExpectedCompletions(for: period)
        let completionRate =
            expectedDays > 0 ? Double(completed) / Double(expectedDays) : 0.0

        return HabitStats(
            totalCompletions: completed,
            partialCompletions: partial,
            missedDays: missed,
            skippedDays: skipped,
            totalValue: totalValue,
            averageValue: averageValue,
            completionRate: completionRate,
            currentStreak: habit.currentStreak,
            longestStreak: habit.longestStreak
        )
    }

    func createHabitFromTemplate(_ template: HabitTemplate) -> Habit {
        let habit = Habit(
            name: template.name,
            habitDescription: template.habitDescription,
            category: template.category,
            frequency: template.frequency,
            type: template.type,
            targetValue: template.targetValue,
            unit: template.unit,
            colorHex: template.colorHex,
            icon: template.icon
        )

        template.usageCount += 1
        modelContext.insert(habit)
        saveContext()

        return habit
    }

    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
}

// MARK: - Statistics Model

struct HabitStats {
    let totalCompletions: Int
    let partialCompletions: Int
    let missedDays: Int
    let skippedDays: Int
    let totalValue: Int
    let averageValue: Double
    let completionRate: Double
    let currentStreak: Int
    let longestStreak: Int

    var totalAttempts: Int {
        totalCompletions + partialCompletions + missedDays + skippedDays
    }

    var successRate: Double {
        guard totalAttempts > 0 else { return 0.0 }
        return Double(totalCompletions) / Double(totalAttempts)
    }
}

// MARK: - Filtering and Sorting

struct HabitFilter {
    var categories: Set<HabitCategory>
    var frequencies: Set<HabitFrequency>
    var statuses: Set<HabitStatus>
    var hasReminder: Bool?
    var minimumStreak: Int?
    var searchText: String

    init() {
        self.categories = Set(HabitCategory.allCases)
        self.frequencies = Set(HabitFrequency.allCases)
        self.statuses = Set(HabitStatus.allCases)
        self.hasReminder = nil
        self.minimumStreak = nil
        self.searchText = ""
    }

    func matches(_ habit: Habit) -> Bool {
        // Category filter
        guard categories.contains(habit.category) else { return false }

        // Frequency filter
        guard frequencies.contains(habit.frequency) else { return false }

        // Status filter
        guard statuses.contains(habit.status) else { return false }

        // Reminder filter
        if let hasReminder = hasReminder {
            if hasReminder != habit.isReminderEnabled { return false }
        }

        // Minimum streak filter
        if let minimumStreak = minimumStreak {
            if habit.currentStreak < minimumStreak { return false }
        }

        // Search text filter
        if !searchText.isEmpty {
            let searchLower = searchText.lowercased()
            let nameMatch = habit.name.lowercased().contains(searchLower)
            let descriptionMatch =
                habit.habitDescription?.lowercased().contains(searchLower)
                ?? false
            let notesMatch =
                habit.notes?.lowercased().contains(searchLower) ?? false

            if !(nameMatch || descriptionMatch || notesMatch) {
                return false
            }
        }

        return true
    }
}

enum HabitSortOption: String, CaseIterable {
    case name = "name"
    case createdDate = "createdDate"
    case streak = "streak"
    case completionRate = "completionRate"
    case category = "category"
    case frequency = "frequency"

    var displayName: String {
        switch self {
        case .name: return "Name"
        case .createdDate: return "Created Date"
        case .streak: return "Current Streak"
        case .completionRate: return "Completion Rate"
        case .category: return "Category"
        case .frequency: return "Frequency"
        }
    }

    func sortDescriptor(ascending: Bool = true) -> SortDescriptor<Habit> {
        switch self {
        case .name:
            return SortDescriptor(
                \.name,
                order: ascending ? .forward : .reverse
            )
        case .createdDate:
            return SortDescriptor(
                \.createdAt,
                order: ascending ? .forward : .reverse
            )
        case .streak:
            return SortDescriptor(
                \.currentStreak,
                order: ascending ? .forward : .reverse
            )
        case .completionRate:
            // Note: This would need to be calculated, simplified for example
            return SortDescriptor(
                \.totalCompletions,
                order: ascending ? .forward : .reverse
            )
        case .category:
            return SortDescriptor(
                \.category.rawValue,
                order: ascending ? .forward : .reverse
            )
        case .frequency:
            return SortDescriptor(
                \.frequency.rawValue,
                order: ascending ? .forward : .reverse
            )
        }
    }
}

// MARK: - Date Utilities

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

// MARK: - Validation Helpers

extension Habit {
    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && targetValue > 0 && startDate <= Date()
    }

    func validateCompletion(value: Int) -> Bool {
        switch type {
        case .boolean:
            return value == 0 || value == 1
        case .numeric, .duration, .checklist, .periodic, .streak:
            return value >= 0 && value <= targetValue * 2  // Allow some flexibility
        }
    }
}

// MARK: - Notification Scheduling Helpers

extension HabitReminder {
    func scheduleNotification() {
        // This would integrate with UNUserNotificationCenter
        // Implementation depends on your notification strategy
    }

    func cancelNotification() {
        // Cancel scheduled notification
    }
}

// MARK: - Export/Import Support

struct HabitExportData: Codable {
    let habits: [HabitExportItem]
    let exportDate: Date
    let appVersion: String
}

struct HabitExportItem: Codable {
    let name: String
    let description: String?
    let category: HabitCategory
    let frequency: HabitFrequency
    let type: HabitType
    let targetValue: Int
    let unit: String?
    let colorHex: String
    let icon: String
    let completions: [CompletionExportItem]
}

struct CompletionExportItem: Codable {
    let date: Date
    let value: Int
    let status: CompletionStatus
    let notes: String?
}

extension Habit {
    func toExportItem() -> HabitExportItem {
        HabitExportItem(
            name: name,
            description: habitDescription,
            category: category,
            frequency: frequency,
            type: type,
            targetValue: targetValue,
            unit: unit,
            colorHex: colorHex,
            icon: icon,
            completions: completions.map { completion in
                CompletionExportItem(
                    date: completion.date,
                    value: completion.value,
                    status: completion.status,
                    notes: completion.notes
                )
            }
        )
    }

    static func fromExportItem(_ item: HabitExportItem) -> Habit {
        let habit = Habit(
            name: item.name,
            habitDescription: item.description,
            category: item.category,
            frequency: item.frequency,
            type: item.type,
            targetValue: item.targetValue,
            unit: item.unit,
            colorHex: item.colorHex,
            icon: item.icon
        )

        return habit
    }
}
