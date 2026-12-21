//
//  Habit.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
 
import Foundation
import SwiftData
import SwiftUI

@Model
final class Habit {
    var id: UUID = UUID()
        var name: String = ""
        var habitDescription: String? = nil
        var category: HabitCategory = HabitCategory.other  // Use your default category
        var frequency: HabitFrequency = HabitFrequency.daily  // Use your default frequency
        var status: HabitStatus = HabitStatus.active  // Use your default status
        var type: HabitType = HabitType.boolean  // Use your default type
        var entries: [Date] = []
        var completedTime: Int?
        
        // Target and measurement
        var targetValue: Int = 1
        var unit: String? = nil
        var isQuantifiable: Bool = false
        
        // Scheduling
        var reminderTime: Date? = nil
        var isReminderEnabled: Bool = false
        var customFrequencyDays: [WeekDay]? = nil
        var monthlyDay: Int? = nil
        
        // Visual customization
        var colorHex: String = "#007AFF"
        var icon: String = "checkmark.circle.fill"
        /// Position in the Habits tab's custom order (1, 2, 3…). 0 = never ordered, shown last.
        var sortOrder: Int = 0
        /// When in the day the habit belongs ("morning", "afternoon", "evening", "anytime").
        /// nil for habits made before this existed: they follow their reminder time.
        var timeOfDayRaw: String? = nil
        /// User labels such as "Work" or "Health" (F-57). Optional so iCloud sync accepts it.
        var tags: [String]? = nil
    
    
      // Metadata
      var createdAt: Date = Date()
      var updatedAt: Date = Date()
      var startDate: Date = Date()
      var endDate: Date? = nil
      var notes: String? = nil
      var lastCompletedDate: Date? = nil
      
      // Statistics
      var currentStreak: Int = 0
      var longestStreak: Int = 0
      var totalCompletions: Int = 0
      var totalAttempts: Int = 0
      
      // Sharing
      var isShared: Bool = false
      var sharedHabitId: UUID? = nil // Unique ID for the shared habit template
      var teamId: UUID? = nil // ID of the team this habit is shared with
      
      // Relationships - MUST be optional with ?
      @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
      var completions: [HabitCompletion]? = []
      
      @Relationship(deleteRule: .cascade, inverse: \HabitActivation.habit)
      var activations: [HabitActivation]? = []
     
    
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
        self.entries=[]
        self.completedTime = 0
    }

    // MARK: - Date Scheduling Logic
    
    /// Checks if habit is scheduled for a specific date based on frequency and date range
    /// - Parameter date: The date to check
    /// - Returns: True if habit should appear on this date
    func isScheduledForDate(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let startOfDate = calendar.startOfDay(for: date)
        let startOfHabit = calendar.startOfDay(for: startDate)
        
        // Check if date is within habit's active date range
        guard startOfDate >= startOfHabit else { return false }
        if let endDate = endDate {
            let startOfEnd = calendar.startOfDay(for: endDate)
            guard startOfDate <= startOfEnd else { return false }
        }
        
        // Check if habit is active (not paused, completed, or archived)
        guard status == .active || status == .disactive else { return false }
        return isOnSchedule(date)
    }

    /// Whether the date falls on the habit's schedule (frequency and date range), whatever its
    /// status. Used for the stats of paused and archived habits.
    func isOnSchedule(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let startOfDate = calendar.startOfDay(for: date)
        guard startOfDate >= calendar.startOfDay(for: startDate) else { return false }
        if let endDate, startOfDate > calendar.startOfDay(for: endDate) { return false }

        // Check frequency-based scheduling
        switch frequency {
        case .daily:
            return true
            
        case .weekly, .custom:
            // No days picked (older habits): any day of the week counts, the same rule the
            // reminders and the widget use, so the habit never silently disappears.
            guard let customDays = customFrequencyDays, !customDays.isEmpty else { return true }
            let weekday = calendar.component(.weekday, from: date)
            return customDays.contains { $0.rawValue == weekday }

        case .monthly:
            let day = calendar.component(.day, from: date)
            return day == effectiveMonthlyDay(in: date)
        }
    }
    
    /// The habit's tags, trimmed, without duplicates, in A–Z order.
    var tagList: [String] {
        Habit.cleanTags(tags ?? [])
    }

    /// Trims, drops empties and case-insensitive duplicates, and sorts A–Z.
    static func cleanTags(_ raw: [String]) -> [String] {
        var seen = Set<String>()
        return raw.compactMap { tag in
            let t = tag.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !t.isEmpty, seen.insert(t.lowercased()).inserted else { return nil }
            return String(t.prefix(24))
        }
        .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    /// The day of the month a monthly habit is due: its chosen day (or the start date's day),
    /// moved to the month's last day in shorter months (e.g. the 31st → 30 April).
    func effectiveMonthlyDay(in date: Date) -> Int {
        let calendar = Calendar.current
        let wanted = monthlyDay ?? calendar.component(.day, from: startDate)
        let daysInMonth = calendar.range(of: .day, in: .month, for: date)?.count ?? 28
        return min(max(1, wanted), daysInMonth)
    }

    /// Checks if habit is due today (legacy method for backward compatibility)
    /// - Parameters:
    ///   - weekday: Current weekday (1-7, where 1 is Sunday)
    ///   - dayOfMonth: Current day of month (1-31)
    /// - Returns: True if habit is due today
    func isDueToday(weekday: Int, dayOfMonth: Int) -> Bool {
        return isScheduledForDate(Date())
    }
    
    /// Checks if habit is due today using current date
    var isDueToday: Bool {
        return isScheduledForDate(Date())
    }
}
// MARK: - Extensions and Computed Properties

extension Habit {
    /// The habit's color from the ink palette (nearest ink for older stored colors).
    var swiftUIColor: Color {
        Ink.nearest(toHex: colorHex).color
    }

        var completionRate: Double {
            guard totalAttempts > 0 else { return 0.0 }
            return Double(totalCompletions) / Double(totalAttempts)
        }

    var recentCompletions: [HabitCompletion] {
       ( completions ?? [])
            .sorted { $0.date > $1.date }
            .prefix(30)
            .map { $0 }
    }

    var todaysCompletion: HabitCompletion? {
        let today = Calendar.current.startOfDay(for: Date())
        return (completions ?? []).first { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: today)
        }
    }

    var todaysActivation: HabitActivation? {
        let today = Calendar.current.startOfDay(for: Date())
        return (activations ?? []).first { completion in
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

    // MARK: - Streaks

    /// How many missed days per calendar week are forgiven without breaking a streak.
    static let streakFreezesPerWeek = 1

    /// Whether the habit has a real schedule. Weekly/custom habits without chosen days and monthly
    /// habits without a day are treated as daily for streak purposes.
    private var hasSchedule: Bool {
        switch frequency {
        case .daily: return true
        case .weekly, .custom: return !(customFrequencyDays ?? []).isEmpty
        case .monthly: return true
        }
    }

    /// Walks back from today counting completed days.
    /// - Unscheduled days (rest days) don't break the streak.
    /// - Today doesn't break it while there's still time to do it.
    /// - One missed scheduled day per week is "frozen" instead of resetting the streak.
    func calculateStreak(asOf now: Date = Date()) -> (current: Int, freezeUsedThisWeek: Bool) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let firstDay = calendar.startOfDay(for: startDate)
        let completedDays = Set(
            (completions ?? [])
                .filter { $0.status == .completed }
                .map { calendar.startOfDay(for: $0.date) }
        )
        // Skipped days (vacation, sick day) are treated like rest days
        let skippedDays = Set(
            (completions ?? [])
                .filter { $0.status == .skipped }
                .map { calendar.startOfDay(for: $0.date) }
        )
        let scheduled = hasSchedule
        func weekStart(_ day: Date) -> Date {
            calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
        }

        var streak = 0
        var freezesPerWeek: [Date: Int] = [:]
        var pendingFreezes: [Date] = []      // only count once a completed day lies beyond them
        var committedFreezeWeeks = Set<Date>()
        var day = today

        for _ in 0..<3650 {
            // Completions before the start date (e.g. backfilled) still count
            if day < firstDay && !completedDays.contains(day) { break }

            if completedDays.contains(day) {
                streak += 1
                committedFreezeWeeks.formUnion(pendingFreezes)
                pendingFreezes.removeAll()
            } else if skippedDays.contains(day) || (scheduled && !isScheduledForDate(day)) {
                // rest day or skipped day
            } else if day == today {
                // still time left today
            } else {
                let week = weekStart(day)
                guard freezesPerWeek[week, default: 0] < Self.streakFreezesPerWeek else { break }
                freezesPerWeek[week, default: 0] += 1
                pendingFreezes.append(week)
            }

            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }

        return (streak, committedFreezeWeeks.contains(weekStart(today)))
    }

    /// True when this week's streak freeze has been used to keep the streak alive.
    var usedStreakFreezeThisWeek: Bool {
        calculateStreak().freezeUsedThisWeek
    }

    func updateStreak() {
        let streak = calculateStreak().current
        // Only write when something changed, to avoid needless CloudKit sync traffic
        if currentStreak != streak {
            currentStreak = streak
            updatedAt = Date()
        }
        if streak > longestStreak {
            longestStreak = streak
        }
    }

    func getCompletionStatus(for date: Date) -> CompletionStatus? {
        let calendar = Calendar.current
        return (completions ?? []).first { completion in
            calendar.isDate(completion.date, inSameDayAs: date)
        }?.status
    }

    func getProgress(for period: DateInterval) -> Double {
        let relevantCompletions = (completions ?? []).filter { completion in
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

  
    /// Skips today (it won't break the streak). Goes through the single write path.
    func skipToday() {
        HabitActions.setSkipped(self, true, on: Date())
    }

    /// Records a check-in for the day. `value` nil means fully done. Everything goes through
    /// `HabitActions`, which keeps one record per day and recomputes the counters.
    func completeToday(
        value: Int? = nil,
        notes: String? = nil,
        mood: Int? = nil,
        date: Date? = nil
    ) {
        let targetDate = date ?? Date()
        HabitActions.setValue(self, to: value ?? HabitActions.fullValue(for: self), on: targetDate)
        if notes != nil || mood != nil {
            HabitActions.setContext(self, note: notes, mood: mood, on: targetDate)
        }
    }

    /// Tells the app a habit was just finished today, so it can celebrate.
    /// Ignored for other days (back-filling yesterday shouldn't set off confetti).
    func announceCompleted(on date: Date) {
        guard Calendar.current.isDateInToday(date) else { return }
        NotificationCenter.default.post(name: .habitCompleted, object: nil, userInfo: ["id": id])
    }
}

extension Notification.Name {
    /// Posted when a habit reaches today's target. userInfo["id"] is the habit's UUID.
    static let habitCompleted = Notification.Name("habitCompleted")
}

extension Habit {
    static var sampleHabits: [Habit] {
        [
                Habit(
                    name: "Gym Workout",
                    habitDescription: "Strength training and cardio at the gym",
                    category: .fitness,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 3,
                    unit: "days",
                    colorHex: "#FF6B6B",
                    icon: "figure.strengthtraining.traditional",
                    startDate: Date().addingTimeInterval(-7 * 24 * 60 * 60) // Started 1 week ago
                ),
                
                Habit(
                    name: "Meal Prep Sunday",
                    habitDescription: "Prepare healthy meals for the week",
                    category: .health,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 1,
                    unit: nil,
                    colorHex: "#4ECDC4",
                    icon: "takeoutbag.and.cup.and.straw",
                    startDate: Date().addingTimeInterval(-14 * 24 * 60 * 60) // Started 2 weeks ago
                ),
                
                Habit(
                    name: "Budget Review",
                    habitDescription: "Track expenses and update budget",
                    category: .finance,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 30,
                    unit: "minutes",
                    colorHex: "#FFD166",
                    icon: "dollarsign.circle",
                    startDate: Date().addingTimeInterval(-21 * 24 * 60 * 60) // Started 3 weeks ago
                ),
                
                Habit(
                    name: "House Cleaning",
                    habitDescription: "Deep clean the house",
                    category: .productivity,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 1,
                    unit: nil,
                    colorHex: "#06D6A0",
                    icon: "house",
                    startDate: Date().addingTimeInterval(-30 * 24 * 60 * 60) // Started 30 days ago
                ),
                
                Habit(
                    name: "Team Meeting",
                    habitDescription: "Weekly team sync and planning",
                    category: .creativity,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 60,
                    unit: "minutes",
                    colorHex: "#118AB2",
                    icon: "person.2",
                    startDate: Date().addingTimeInterval(-60 * 24 * 60 * 60) // Started 60 days ago
                ),
                
                Habit(
                    name: "Family Dinner",
                    habitDescription: "Family dinner without distractions",
                    category: .social,
                    frequency: .weekly,
                    type: .boolean,
                    targetValue: 1,
                    unit: nil,
                    colorHex: "#EF476F",
                    icon: "fork.knife",
                    startDate: Date().addingTimeInterval(-90 * 24 * 60 * 60) // Started 90 days ago
                ),
                
                Habit(
                    name: "Podcast Recording",
                    habitDescription: "Record weekly podcast episode",
                    category: .mindfulness,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 90,
                    unit: "minutes",
                    colorHex: "#9B5DE5",
                    icon: "mic",
                    startDate: Date().addingTimeInterval(-120 * 24 * 60 * 60) // Started 120 days ago
                ),
                
                Habit(
                    name: "Language Practice",
                    habitDescription: "Spanish conversation practice",
                    category: .learning,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 120,
                    unit: "minutes",
                    colorHex: "#00BBF9",
                    icon: "bubble.left.and.bubble.right",
                    startDate: Date().addingTimeInterval(-45 * 24 * 60 * 60) // Started 45 days ago
                ),
                
                Habit(
                    name: "Gardening",
                    habitDescription: "Water and maintain garden plants",
                    category: .creativity,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 60,
                    unit: "minutes",
                    colorHex: "#2ECC71",
                    icon: "leaf",
                    startDate: Date().addingTimeInterval(-180 * 24 * 60 * 60) // Started 180 days ago
                ),
                
                Habit(
                    name: "Grocery Shopping",
                    habitDescription: "Weekly grocery shopping trip",
                    category: .other,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 1,
                    unit: nil,
                    colorHex: "#F39C12",
                    icon: "cart",
                    startDate: Date().addingTimeInterval(-15 * 24 * 60 * 60) // Started 15 days ago
                ),
                
                Habit(
                    name: "Book Club Reading",
                    habitDescription: "Weekly reading for book club",
                    category: .learning,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 50,
                    unit: "pages",
                    colorHex: "#3498DB",
                    icon: "book",
                    startDate: Date().addingTimeInterval(-75 * 24 * 60 * 60) // Started 75 days ago
                ),
                
                Habit(
                    name: "Meditation Group",
                    habitDescription: "Weekly meditation session with group",
                    category: .mindfulness,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 45,
                    unit: "minutes",
                    colorHex: "#9B59B6",
                    icon: "brain.head.profile",
                    startDate: Date().addingTimeInterval(-100 * 24 * 60 * 60) // Started 100 days ago
                ),
                
                Habit(
                    name: "Car Maintenance",
                    habitDescription: "Weekly car wash and check",
                    category: .productivity,
                    frequency: .weekly,
                    type: .boolean,
                    targetValue: 1,
                    unit: nil,
                    colorHex: "#E74C3C",
                    icon: "car",
                    startDate: Date().addingTimeInterval(-50 * 24 * 60 * 60) // Started 50 days ago
                ),
                
                Habit(
                    name: "Social Media Planning",
                    habitDescription: "Plan weekly social media content",
                    category: .mindfulness,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 120,
                    unit: "minutes",
                    colorHex: "#1ABC9C",
                    icon: "square.and.arrow.up",
                    startDate: Date().addingTimeInterval(-85 * 24 * 60 * 60) // Started 85 days ago
                ),
                
                Habit(
                    name: "Volunteer Work",
                    habitDescription: "Weekly volunteering at food bank",
                    category: .social,
                    frequency: .weekly,
                    type: .periodic,
                    targetValue: 180,
                    unit: "minutes",
                    colorHex: "#E67E22",
                    icon: "hands.clap",
                    startDate: Date().addingTimeInterval(-200 * 24 * 60 * 60) // Started 200 days ago
                ),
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
            Habit(
                name: "Morning Routine",
                habitDescription: "Complete morning routine including making bed, stretching, and planning",
                category: .health,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#FF6B6B",
                icon: "sunrise.fill",
                startDate: Date().addingTimeInterval(-30 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Daily Exercise",
                habitDescription: "30 minutes of physical activity",
                category: .fitness,
                frequency: .daily,
                type: .periodic,
                targetValue: 30,
                unit: "minutes",
                colorHex: "#4ECDC4",
                icon: "figure.run",
                startDate: Date().addingTimeInterval(-45 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Meditation",
                habitDescription: "10 minutes of mindfulness meditation",
                category: .mindfulness,
                frequency: .daily,
                type: .periodic,
                targetValue: 10,
                unit: "minutes",
                colorHex: "#45B7D1",
                icon: "brain.head.profile",
                startDate: Date().addingTimeInterval(-60 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Drink Water",
                habitDescription: "Drink 8 glasses of water daily",
                category: .health,
                frequency: .daily,
                type: .periodic,
                targetValue: 8,
                unit: "glasses",
                colorHex: "#3498DB",
                icon: "drop.fill",
                startDate: Date().addingTimeInterval(-15 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Read Daily",
                habitDescription: "Read for at least 20 minutes",
                category: .learning,
                frequency: .daily,
                type: .periodic,
                targetValue: 20,
                unit: "minutes",
                colorHex: "#9B59B6",
                icon: "book.fill",
                startDate: Date().addingTimeInterval(-90 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Journal Writing",
                habitDescription: "Write in gratitude journal",
                category: .creativity,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#E74C3C",
                icon: "pencil",
                startDate: Date().addingTimeInterval(-120 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Healthy Breakfast",
                habitDescription: "Eat a nutritious breakfast",
                category: .health,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#2ECC71",
                icon: "fork.knife",
                startDate: Date().addingTimeInterval(-10 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Evening Planning",
                habitDescription: "Plan next day's tasks",
                category: .productivity,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#F39C12",
                icon: "list.bullet",
                startDate: Date().addingTimeInterval(-25 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Skincare Routine",
                habitDescription: "Complete morning and evening skincare",
                category: .health,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#E84393",
                icon: "face.smiling",
                startDate: Date().addingTimeInterval(-7 * 24 * 60 * 60)
            ),
            
            Habit(
                name: "Walking",
                habitDescription: "Walk 10,000 steps",
                category: .fitness,
                frequency: .daily,
                type: .duration,
                targetValue: 10000,
                unit: "steps",
                colorHex: "#1ABC9C",
                icon: "figure.walk",
                startDate: Date().addingTimeInterval(-180 * 24 * 60 * 60)
            )
        ]
    }
}

extension Habit {
    static func activeHabits() -> Predicate<Habit> {
        #Predicate<Habit> { habit in
            habit.status.rawValue == "active"
        }
    }

//    static func habitsForCategory(_ category: HabitCategory) -> Predicate<Habit>
//    {
//        #Predicate<Habit> { habit in
//            habit.category == category
//        }
//    }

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

extension Habit {
    /// SwiftData predicate to fetch habits scheduled for a specific date
    /// Note: This predicate checks date ranges and basic frequency, but complex frequency logic
    /// (like weekly custom days) should be filtered in memory after fetching
    /// - Parameter date: The date to check
    /// - Returns: A predicate that can be used with FetchDescriptor
    static func habitsScheduledForDate(_ date: Date) -> Predicate<Habit> {
        let calendar = Calendar.current
        let startOfDate = calendar.startOfDay(for: date)
        let endOfDate = calendar.date(byAdding: .day, value: 1, to: startOfDate)!
        
        return #Predicate<Habit> { habit in
            habit.startDate <= endOfDate &&
            (habit.endDate == nil || habit.endDate! >= startOfDate) &&
            (habit.status.rawValue == "active" || habit.status.rawValue == "disActive")
        }
    }
    
    /// SwiftData predicate to fetch active habits scheduled for a specific date
    /// - Parameter date: The date to check
    /// - Returns: A predicate that can be used with FetchDescriptor
    static func activeHabitsScheduledForDate(_ date: Date) -> Predicate<Habit> {
        let calendar = Calendar.current
        let startOfDate = calendar.startOfDay(for: date)
        let endOfDate = calendar.date(byAdding: .day, value: 1, to: startOfDate)!
        
        return #Predicate<Habit> { habit in
            habit.startDate <= endOfDate &&
            (habit.endDate == nil || habit.endDate! >= startOfDate) &&
            habit.status.rawValue == "active"
        }
    }
    
    /// SwiftData predicate to fetch active habits scheduled for a specific date with category filter
    /// - Parameters:
    ///   - date: The date to check
    ///   - category: Category to filter by
    /// - Returns: A predicate that can be used with FetchDescriptor
    static func activeHabitsScheduledForDate(_ date: Date, category: HabitCategory) -> Predicate<Habit> {
        let calendar = Calendar.current
        let startOfDate = calendar.startOfDay(for: date)
        let endOfDate = calendar.date(byAdding: .day, value: 1, to: startOfDate)!
        
        return #Predicate<Habit> { habit in
            habit.startDate <= endOfDate &&
            (habit.endDate == nil || habit.endDate! >= startOfDate) &&
            habit.status.rawValue == "active" &&
            habit.category == category
        }
    }
}
extension Calendar {
    func startOfDay(for date: Date) -> Date {
        return self.date(bySettingHour: 0, minute: 0, second: 0, of: date)!
    }
}

/// The part of the day a habit belongs to, for the Habits tab's day bands.
enum HabitTimeOfDay: String, CaseIterable, Identifiable {
    case morning, afternoon, evening, anytime

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    /// The band a clock time falls in: before noon, before 5 PM, or later.
    static func band(for date: Date, calendar: Calendar = .current) -> HabitTimeOfDay {
        let hour = calendar.component(.hour, from: date)
        if hour < 12 { return .morning }
        if hour < 17 { return .afternoon }
        return .evening
    }
}

extension Habit {
    var timeOfDay: HabitTimeOfDay {
        get {
            if let timeOfDayRaw, let value = HabitTimeOfDay(rawValue: timeOfDayRaw) { return value }
            if isReminderEnabled, let reminderTime { return HabitTimeOfDay.band(for: reminderTime) }
            return .anytime
        }
        set { timeOfDayRaw = newValue.rawValue }
    }
}

