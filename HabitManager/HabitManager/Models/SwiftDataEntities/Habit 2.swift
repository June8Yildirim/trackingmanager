//import SwiftUI
//import SwiftData
//
//// MARK: - Enhanced Models
//
//@Model
//final class Habit {
//    var id: UUID
//    var name: String
//    var habitDescription: String?
//    var category: HabitCategory
//    var frequency: HabitFrequency
//    var type: HabitType
//    var targetValue: Int
//    var unit: String?
//    var colorHex: String
//    var icon: String
//    var status: HabitStatus
//    var isArchived: Bool
//    
//    // Frequency settings
//    var customFrequencyDays: [WeekDay]?
//    var monthlyDay: Int?
//    
//    // Reminder settings
//    var reminderTime: Date?
//    var isReminderEnabled: Bool
//    
//    // Tracking metrics
//    var currentStreak: Int
//    var longestStreak: Int
//    var totalCompletions: Int
//    var totalAttempts: Int
//    var completionRate: Double
//    
//    // Dates
//    var createdAt: Date
//    var updatedAt: Date
//    var startDate: Date
//    var lastCompletedDate: Date?
//    
//    // Relationships
//    @Relationship(deleteRule: .cascade) var completions: [HabitCompletion] = []
//    var notes: String?
//    
//    init(
//        name: String,
//        description: String? = nil,
//        category: HabitCategory = .other,
//        frequency: HabitFrequency = .daily,
//        type: HabitType = .boolean,
//        targetValue: Int = 1,
//        unit: String? = nil,
//        colorHex: String = Color.blue.toHex(),
//        icon: String = "checkmark.circle.fill",
//        status: HabitStatus = .active,
//        startDate: Date = Date()
//    ) {
//        self.id = UUID()
//        self.name = name
//        self.habitDescription = description
//        self.category = category
//        self.frequency = frequency
//        self.type = type
//        self.targetValue = targetValue
//        self.unit = unit
//        self.colorHex = colorHex
//        self.icon = icon
//        self.status = status
//        self.isArchived = false
//        self.isReminderEnabled = false
//        self.currentStreak = 0
//        self.longestStreak = 0
//        self.totalCompletions = 0
//        self.totalAttempts = 0
//        self.completionRate = 0.0
//        self.createdAt = Date()
//        self.updatedAt = Date()
//        self.startDate = startDate
//    }
//    
//    // Computed properties
//    var swiftUIColor: Color {
//        Color(hex: colorHex) ?? .blue
//    }
//    
//    var isCompletedToday: Bool {
//        todaysCompletion?.status == .completed
//    }
//    
//    var todaysCompletion: HabitCompletion? {
//        let calendar = Calendar.current
//        let today = calendar.startOfDay(for: Date())
//        
//        return completions.first { completion in
//            calendar.isDate(completion.date, inSameDayAs: today)
//        }
//    }
//    
//    var isDueToday: Bool {
//        let calendar = Calendar.current
//        let today = Date()
//        
//        guard status == .active else { return false }
//        
//        switch frequency {
//        case .daily:
//            return true
//            
//        case .weekly:
//            guard let customDays = customFrequencyDays else { return true }
//            let weekday = calendar.component(.weekday, from: today)
//            return customDays.contains(WeekDay(rawValue: weekday) ?? .sunday)
//            
//        case .monthly:
//            guard let day = monthlyDay else { return true }
//            let dayOfMonth = calendar.component(.day, from: today)
//            return dayOfMonth == day
//            
//        case .custom:
//            return true // Custom logic would go here
//        }
//    }
//    
//    func updateStreak() {
//        let calendar = Calendar.current
//        let today = calendar.startOfDay(for: Date())
//        
//        guard let lastCompletion = completions
//            .filter({ $0.status == .completed })
//            .sorted(by: { $0.date > $1.date })
//            .first else {
//            currentStreak = 0
//            return
//        }
//        
//        let lastCompletionDate = calendar.startOfDay(for: lastCompletion.date)
//        
//        if calendar.isDate(lastCompletionDate, inSameDayAs: today) {
//            // Completed today, check if we're continuing a streak
//            let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
//            
//            if let previousCompletion = completions
//                .filter({ $0.status == .completed })
//                .first(where: { calendar.isDate($0.date, inSameDayAs: yesterday) }) {
//                
//                currentStreak += 1
//            } else {
//                currentStreak = 1
//            }
//        } else {
//            currentStreak = 0
//        }
//        
//        longestStreak = max(longestStreak, currentStreak)
//    }
//    
//    func updateCompletionRate() {
//        guard totalAttempts > 0 else {
//            completionRate = 0.0
//            return
//        }
//        completionRate = Double(totalCompletions) / Double(totalAttempts)
//    }
//    
//    func skipToday() {
//        let calendar = Calendar.current
//        let today = calendar.startOfDay(for: Date())
//        
//        // Check if already has a completion for today
//        guard completions.first(where: { calendar.isDate($0.date, inSameDayAs: today) }) == nil else {
//            return
//        }
//        
//        let completion = HabitCompletion(
//            habit: self,
//            date: Date(),
//            value: 0,
//            status: .skipped
//        )
//        
//        completions.append(completion)
//        totalAttempts += 1
//        updateCompletionRate()
//        updatedAt = Date()
//    }
//    
//    func completeToday(value: Int? = nil, notes: String? = nil, mood: Int? = nil) {
//        let calendar = Calendar.current
//        let today = calendar.startOfDay(for: Date())
//        
//        // Remove any existing completion for today
//        completions.removeAll { calendar.isDate($0.date, inSameDayAs: today) }
//        
//        let completionValue = value ?? (type == .boolean ? 1 : targetValue)
//        let status: CompletionStatus = completionValue >= targetValue ? .completed : .partial
//        
//        let completion = HabitCompletion(
//            habit: self,
//            date: Date(),
//            value: completionValue,
//            status: status,
//            notes: notes,
//            mood: mood
//        )
//        
//        completions.append(completion)
//        
//        if status == .completed {
//            totalCompletions += 1
//            lastCompletedDate = Date()
//        }
//        totalAttempts += 1
//        
//        updateStreak()
//        updateCompletionRate()
//        updatedAt = Date()
//    }
//}
//
//@Model
//final class HabitCompletion {
//    var id: UUID
//    var date: Date
//    var value: Int
//    var status: CompletionStatus
//    var notes: String?
//    var mood: Int? // 1-5 scale
//    
//    // Relationship
//    var habit: Habit?
//    
//    init(
//        habit: Habit? = nil,
//        date: Date = Date(),
//        value: Int = 0,
//        status: CompletionStatus = .missed,
//        notes: String? = nil,
//        mood: Int? = nil
//    ) {
//        self.id = UUID()
//        self.habit = habit
//        self.date = date
//        self.value = value
//        self.status = status
//        self.notes = notes
//        self.mood = mood
//    }
//    
//    var displayValue: String {
//        if let habit = habit, let unit = habit.unit {
//            return "\(value) \(unit)"
//        }
//        return status == .completed ? "Completed" : "\(value)"
//    }
//}
//
//// MARK: - Enums
//
//enum HabitStatus: Int, Codable, CaseIterable {
//    case active, paused, completed
//    
//    var displayName: String {
//        switch self {
//        case .active: return "Active"
//        case .paused: return "Paused"
//        case .completed: return "Completed"
//        }
//    }
//    
//    var color: Color {
//        switch self {
//        case .active: return .green
//        case .paused: return .orange
//        case .completed: return .blue
//        }
//    }
//}
//
//enum CompletionStatus: Int, Codable, CaseIterable {
//    case completed, partial, missed, skipped
//    
//    var displayName: String {
//        switch self {
//        case .completed: return "Completed"
//        case .partial: return "Partial"
//        case .missed: return "Missed"
//        case .skipped: return "Skipped"
//        }
//    }
//    
//    var color: Color {
//        switch self {
//        case .completed: return .green
//        case .partial: return .yellow
//        case .missed: return .red
//        case .skipped: return .gray
//        }
//    }
//}
//
//enum HabitCategory: Int, Codable, CaseIterable {
//    case health, fitness, learning, productivity, mindfulness, social, finance, creativity, other
//    
//    var displayName: String {
//        switch self {
//        case .health: return "Health"
//        case .fitness: return "Fitness"
//        case .learning: return "Learning"
//        case .productivity: return "Productivity"
//        case .mindfulness: return "Mindfulness"
//        case .social: return "Social"
//        case .finance: return "Finance"
//        case .creativity: return "Creativity"
//        case .other: return "Other"
//        }
//    }
//    
//    var icon: String {
//        switch self {
//        case .health: return "heart.fill"
//        case .fitness: return "figure.run"
//        case .learning: return "book.fill"
//        case .productivity: return "checkmark.square.fill"
//        case .mindfulness: return "leaf.fill"
//        case .social: return "person.2.fill"
//        case .finance: return "dollarsign.circle.fill"
//        case .creativity: return "paintbrush.fill"
//        case .other: return "circle.fill"
//        }
//    }
//}
//
//enum HabitFrequency: Int, Codable, CaseIterable {
//    case daily, weekly, monthly, custom
//    
//    var displayName: String {
//        switch self {
//        case .daily: return "Daily"
//        case .weekly: return "Weekly"
//        case .monthly: return "Monthly"
//        case .custom: return "Custom"
//        }
//    }
//}
//
//enum HabitType: Int, Codable, CaseIterable {
//    case boolean, numeric, duration
//    
//    var displayName: String {
//        switch self {
//        case .boolean: return "Yes/No"
//        case .numeric: return "Numeric"
//        case .duration: return "Duration"
//        }
//    }
//}
//
//enum WeekDay: Int, Codable, CaseIterable {
//    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday
//    
//    var displayName: String {
//        switch self {
//        case .sunday: return "Sunday"
//        case .monday: return "Monday"
//        case .tuesday: return "Tuesday"
//        case .wednesday: return "Wednesday"
//        case .thursday: return "Thursday"
//        case .friday: return "Friday"
//        case .saturday: return "Saturday"
//        }
//    }
//    
//    var shortName: String {
//        switch self {
//        case .sunday: return "Sun"
//        case .monday: return "Mon"
//        case .tuesday: return "Tue"
//        case .wednesday: return "Wed"
//        case .thursday: return "Thu"
//        case .friday: return "Fri"
//        case .saturday: return "Sat"
//        }
//    }
//}
//
//enum HabitSortOption: String, CaseIterable {
//    case name, createdDate, streak, completionRate, category, frequency
//    
//    var displayName: String {
//        switch self {
//        case .name: return "Name"
//        case .createdDate: return "Date Created"
//        case .streak: return "Current Streak"
//        case .completionRate: return "Completion Rate"
//        case .category: return "Category"
//        case .frequency: return "Frequency"
//        }
//    }
//}
//
//// MARK: - Helper Extensions
//
//extension Color {
//    func toHex() -> String {
//        let components = UIColor(self).cgColor.components
//        let r = components?[0] ?? 0
//        let g = components?[1] ?? 0
//        let b = components?[2] ?? 0
//        return String(format: "#%02lX%02lX%02lX", lroundf(Float(r * 255)), lroundf(Float(g * 255)), lroundf(Float(b * 255)))
//    }
//    
//    init?(hex: String) {
//        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
//        
//        if hexString.hasPrefix("#") {
//            hexString.removeFirst()
//        }
//        
//        guard hexString.count == 6 else { return nil }
//        
//        var rgbValue: UInt64 = 0
//        Scanner(string: hexString).scanHexInt64(&rgbValue)
//        
//        let red = Double((rgbValue & 0xFF0000) >> 16) / 255.0
//        let green = Double((rgbValue & 0x00FF00) >> 8) / 255.0
//        let blue = Double(rgbValue & 0x0000FF) / 255.0
//        
//        self.init(red: red, green: green, blue: blue)
//    }
//}
//
//extension Calendar {
//    func startOfDay(for date: Date) -> Date {
//        return self.date(bySettingHour: 0, minute: 0, second: 0, of: date)!
//    }
//}
//
//// MARK: - Preview Support
//
//extension ModelContainer {
//    static var habitTrackerContainer: ModelContainer {
//        let schema = Schema([
//            Habit.self,
//            HabitCompletion.self
//        ])
//        
//        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
//        
//        do {
//            return try ModelContainer(for: schema, configurations: configuration)
//        } catch {
//            fatalError("Could not create ModelContainer: \(error)")
//        }
//    }
//}
//
//struct HabitStats {
//    let totalCompletions: Int
//    let partialCompletions: Int
//    let missedDays: Int
//    let skippedDays: Int
//    let totalValue: Int
//    let averageValue: Double
//    let completionRate: Double
//    let currentStreak: Int
//    let longestStreak: Int
//}
//
//  Habit.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
//
//  Habit.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
//import Foundation
//import SwiftUI
//import SwiftData
//
//
//
//@Model
//final class Habit {
//    var id: UUID
//    var name: String
//    var habitDescription: String?
//    var category: HabitCategory
//    var frequency: HabitFrequency
//    var status: HabitStatus
//    var type: HabitType
//    
//    // Target and measurement
//    var targetValue: Int
//    var unit: String?
//    var isQuantifiable: Bool
//    
//    // Scheduling
//    var reminderTime: Date?
//    var isReminderEnabled: Bool
//    var customFrequencyDays: [WeekDay]? // For custom frequency
//    var monthlyDay: Int? // For monthly habits (1-31)
//    
//    // Visual customization
//    var colorHex: String
//    var icon: String
//    
//    // Metadata
//    var createdAt: Date
//    var updatedAt: Date
//    var startDate: Date
//    var endDate: Date?
//    var notes: String?
//    var lastCompletedDate: Date?
//    
//    // Statistics
//    var currentStreak: Int
//    var longestStreak: Int
//    var totalCompletions: Int
//    var totalAttempts: Int
//    var completionRate: Double
//    //Double {
////        guard totalAttempts > 0 else { return 0.0 }
////        return Double(totalCompletions) / Double(totalAttempts)
////    }
//
//
//
//    // Relationships
//    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
//    var completions: [HabitCompletion]
//    
//    @Relationship(deleteRule: .cascade, inverse: \HabitReminder.habit)
//    var reminders: [HabitReminder]
//    
//    @Relationship(deleteRule: .cascade, inverse: \HabitMilestone.habit)
//    var milestones: [HabitMilestone]
//    
//    @Relationship(deleteRule: .cascade, inverse: \HabitTag.habits)
//    var tags: [HabitTag]
//    
//    init(
//        name: String,
//        habitDescription: String? = nil,
//        category: HabitCategory = .other,
//        frequency: HabitFrequency = .daily,
//        type: HabitType = .boolean,
//        targetValue: Int = 1,
//        unit: String? = nil,
//        colorHex: String = "#007AFF",
//        icon: String = "checkmark.circle.fill",
//        startDate: Date = Date()
//    ) {
//        self.id = UUID()
//        self.name = name
//        self.habitDescription = habitDescription
//        self.category = category
//        self.frequency = frequency
//        self.status = .active
//        self.type = type
//        self.targetValue = targetValue
//        self.unit = unit
//        self.isQuantifiable = type != .boolean
//        self.reminderTime = nil
//        self.isReminderEnabled = false
//        self.customFrequencyDays = nil
//        self.monthlyDay = nil
//        self.colorHex = colorHex
//        self.icon = icon
//        self.createdAt = Date()
//        self.updatedAt = Date()
//        self.startDate = startDate
//        self.endDate = nil
//        self.notes = nil
//        self.currentStreak = 0
//        self.longestStreak = 0
//        self.totalCompletions = 0
//        self.totalAttempts = 0
//        self.completionRate = 0.0
//        self.completions = []
//        self.reminders = []
//        self.milestones = []
//        self.tags = []
//        updateCompletionRate()
//    }
//    func updateCompletionRate() {
//        guard totalAttempts > 0 else {
//            completionRate = 0.0
//            return
//        }
//        completionRate = Double(totalCompletions) / Double(totalAttempts)
//    }
//    
//    // Helper method to check if habit is due today
//    func isDueToday(weekday: Int, dayOfMonth: Int) -> Bool {
//        guard status == .active else { return false }
//        
//        switch frequency {
//        case .daily:
//            return true
//        case .weekly:
//            if let customDays = customFrequencyDays {
//                let currentWeekDay = WeekDay(rawValue: weekday)
//                return customDays.contains { $0 == currentWeekDay }
//            }
//            return false
//        case .monthly:
//            return monthlyDay == dayOfMonth
//        case .custom:
//            // Handle custom frequency logic here
//            return false
//        }
//    }
//}
//// MARK: - Extensions and Computed Properties
//
//extension Habit {
//    var swiftUIColor: Color {
//        Color(hex: colorHex) ?? category.color
//    }
//    
////    var completionRate: Double {
////        guard totalAttempts > 0 else { return 0.0 }
////        return Double(totalCompletions) / Double(totalAttempts)
////    }
//    
//    var recentCompletions: [HabitCompletion] {
//        completions
//            .sorted { $0.date > $1.date }
//            .prefix(30)
//            .map { $0 }
//    }
//    
//    var todaysCompletion: HabitCompletion? {
//        let today = Calendar.current.startOfDay(for: Date())
//        return completions.first { completion in
//            Calendar.current.isDate(completion.date, inSameDayAs: today)
//        }
//    }
//    
//    var isCompletedToday: Bool {
//        todaysCompletion?.status == .completed
//    }
//    
//    var nextDueDate: Date? {
//        let calendar = Calendar.current
//        let now = Date()
//        
//        switch frequency {
//        case .daily:
//            return calendar.startOfDay(for: now)
//        case .weekly:
//            guard let customDays = customFrequencyDays, !customDays.isEmpty else {
//                return calendar.dateInterval(of: .weekOfYear, for: now)?.start
//            }
//            // Find next occurrence of any custom day
//            for i in 0..<7 {
//                if let futureDate = calendar.date(byAdding: .day, value: i, to: now) {
//                    let weekday = calendar.component(.weekday, from: futureDate)
//                    if customDays.contains(WeekDay(rawValue: weekday) ?? .sunday) {
//                        return calendar.startOfDay(for: futureDate)
//                    }
//                }
//            }
//            return nil
//        case .monthly:
//            let targetDay = monthlyDay ?? 1
//            let currentMonth = calendar.dateInterval(of: .month, for: now)
//            if let monthStart = currentMonth?.start,
//               let targetDate = calendar.date(byAdding: .day, value: targetDay - 1, to: monthStart),
//               targetDate >= now {
//                return targetDate
//            } else {
//                // Next month
//                if let nextMonth = calendar.date(byAdding: .month, value: 1, to: now),
//                   let nextMonthStart = calendar.dateInterval(of: .month, for: nextMonth)?.start {
//                    return calendar.date(byAdding: .day, value: targetDay - 1, to: nextMonthStart)
//                }
//            }
//            return nil
//        case .custom:
//            return nil // Handle custom logic elsewhere
//        }
//    }
//    
//    func updateStreak() {
//        let sortedCompletions = completions
//            .filter { $0.status == .completed }
//            .sorted { $0.date > $1.date }
//        
//        var streak = 0
//        let calendar = Calendar.current
//        var currentDate = Date()
//        
//        for completion in sortedCompletions {
//            if calendar.isDate(completion.date, inSameDayAs: currentDate) ||
//               calendar.isDate(completion.date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate) {
//                streak += 1
//                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
//            } else {
//                break
//            }
//        }
//        
//        currentStreak = streak
//        longestStreak = max(longestStreak, streak)
//        updatedAt = Date()
//    }
//    
//    func getCompletionStatus(for date: Date) -> CompletionStatus? {
//        let calendar = Calendar.current
//        return completions.first { completion in
//            calendar.isDate(completion.date, inSameDayAs: date)
//        }?.status
//    }
//    
//    func getProgress(for period: DateInterval) -> Double {
//        let relevantCompletions = completions.filter { completion in
//            period.contains(completion.date) && completion.status == .completed
//        }
//        
//        let expectedCompletions = getExpectedCompletions(for: period)
//        guard expectedCompletions > 0 else { return 0.0 }
//        
//        return Double(relevantCompletions.count) / Double(expectedCompletions)
//    }
//    
//      func getExpectedCompletions(for period: DateInterval) -> Int {
//        let calendar = Calendar.current
//        let days = calendar.dateComponents([.day], from: period.start, to: period.end).day ?? 0
//        
//        switch frequency {
//        case .daily:
//            return days
//        case .weekly:
//            return days / 7
//        case .monthly:
//            let months = calendar.dateComponents([.month], from: period.start, to: period.end).month ?? 0
//            return months
//        case .custom:
//            guard let customDays = customFrequencyDays else { return 0 }
//            var count = 0
//            var currentDate = period.start
//            
//            while currentDate <= period.end {
//                let weekday = calendar.component(.weekday, from: currentDate)
//                if customDays.contains(WeekDay(rawValue: weekday) ?? .sunday) {
//                    count += 1
//                }
//                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
//            }
//            return count
//        }
//    }
//    
//    
//    func skipToday() {
//        let calendar = Calendar.current
//        let today = calendar.startOfDay(for: Date())
//        
//        // Check if already has a completion for today
//        guard completions.first(where: { calendar.isDate($0.date, inSameDayAs: today) }) == nil else {
//            return
//        }
//        
//        let completion = HabitCompletion(
//            habit: self,
//            date: Date(),
//            value: 0,
//            status: .skipped
//        )
//        
//        completions.append(completion)
//        totalAttempts += 1
//        updateCompletionRate()
//        updatedAt = Date()
//    }
//    func completeToday(value: Int? = nil, notes: String? = nil, mood: Int? = nil) {
//        let calendar = Calendar.current
//        let today = calendar.startOfDay(for: Date())
//        
//        // Remove any existing completion for today
//        completions.removeAll { calendar.isDate($0.date, inSameDayAs: today) }
//        
//        let completionValue = value ?? (type == .boolean ? 1 : targetValue)
//        let status: CompletionStatus = completionValue >= targetValue ? .completed : .partial
//        
//        let completion = HabitCompletion(
//            habit: self,
//            date: Date(),
//            value: completionValue,
//            status: status,
//            notes: notes,
//            mood: mood
//        )
//        
//        completions.append(completion)
//        
//        if status == .completed {
//            totalCompletions += 1
//            lastCompletedDate = Date()
//        }
//        totalAttempts += 1
//        
//        updateStreak()
//        updateCompletionRate()
//        updatedAt = Date()
//    }
//}
//
//extension Habit {
//    static var sampleHabits: [Habit] {
//        [
//            Habit(
//                name: "Drink Water",
//                habitDescription: "Stay hydrated throughout the day",
//                category: .health,
//                frequency: .daily,
//                type: .numeric,
//                targetValue: 8,
//                unit: "glasses",
//                colorHex: "#007AFF",
//                icon: "drop.fill"
//            ),
//            Habit(
//                name: "Exercise",
//                habitDescription: "Stay active with daily movement",
//                category: .fitness,
//                frequency: .daily,
//                type: .duration,
//                targetValue: 30,
//                unit: "minutes",
//                colorHex: "#FF3B30",
//                icon: "figure.run"
//            ),
//            Habit(
//                name: "Read",
//                habitDescription: "Read for personal growth and enjoyment",
//                category: .learning,
//                frequency: .daily,
//                type: .duration,
//                targetValue: 20,
//                unit: "minutes",
//                colorHex: "#5856D6",
//                icon: "book.fill"
//            ),
//            Habit(
//                name: "Meditate",
//                habitDescription: "Practice mindfulness and reduce stress",
//                category: .mindfulness,
//                frequency: .daily,
//                type: .boolean,
//                targetValue: 1,
//                colorHex: "#34C759",
//                icon: "leaf.fill"
//            ),
//            Habit(
//                name: "Review Finances",
//                habitDescription: "Check and manage financial goals",
//                category: .finance,
//                frequency: .weekly,
//                type: .boolean,
//                targetValue: 1,
//                colorHex: "#32D74B",
//                icon: "chart.line.uptrend.xyaxis"
//            )
//        ]
//    }
//}
//
//extension Habit {
//    static func activeHabits() -> Predicate<Habit> {
//        #Predicate<Habit> { habit in
//            habit.status.displayName == "active"
//        }
//    }
//    
//    static func habitsForCategory(_ category: HabitCategory) -> Predicate<Habit> {
//        #Predicate<Habit> { habit in
//            habit.category == category
//        }
//    }
//    
//    static func habitsForFrequency(_ frequency: HabitFrequency) -> Predicate<Habit> {
//        #Predicate<Habit> { habit in
//            habit.frequency == frequency
//        }
//    }
//    
//    static func habitsWithStreak(minimum: Int) -> Predicate<Habit> {
//        #Predicate<Habit> { habit in
//            habit.currentStreak >= minimum
//        }
//    }
//}
//
//extension Calendar {
//    func startOfDay(for date: Date) -> Date {
//        return self.date(bySettingHour: 0, minute: 0, second: 0, of: date)!
//    }
//}
//
//
