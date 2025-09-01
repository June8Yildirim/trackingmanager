////
////  SampleData.swift
////  HabitManager
////
////  Created by Cuneyt Yildirim on 2025-08-31.
////
//import SwiftUI
//
//// MARK: - Goal Model
//struct SampleGoal: Identifiable, Codable {
//    let id: Int
//    let icon: String
//    let title: String
//    let description: String
//    var remaining: Int
//    var isActive: Bool
//    var color: String
//    let totalTasks: Int
//    let startDate: Date
//    let endDate: Date
//    let priority: SamplePriority
//    let category: SampleCategory
//
//    // New time tracking arrays
//    var completedTimes: [SampleCompletedTime]
//    var skippedTimes: [SampleSkippedTime]
//    var startingTimes: [SampleStartingTime]
//
//    // Computed properties
//    var progress: Double { Double(totalTasks - remaining) / Double(totalTasks) }
//    var daysLeft: Int {
//        Calendar.current.dateComponents([.day], from: Date(), to: endDate).day
//            ?? 0
//    }
//    var isOverdue: Bool { daysLeft < 0 && remaining > 0 }
//    var totalCompletionTime: TimeInterval {
//        completedTimes.reduce(0) {
//            $0 + $1.endingTime.timeIntervalSince($1.startingTime)
//        }
//    }
//
//}
//
//// Sample Data with Enhanced Details
//
//extension SampleGoal {
//    // Mark as completed
//    mutating func markCompleted(startTime: Date, endTime: Date) {
//        let completedTime = SampleCompletedTime(
//            startingTime: startTime,
//            endingTime: endTime
//        )
//        completedTimes.append(completedTime)
//        remaining = max(0, remaining - 1)
//    }
//
//    // Mark as skipped
//    mutating func markSkipped(startTime: Date, endTime: Date) {
//        let skippedTime = SampleSkippedTime(
//            startingTime: startTime,
//            endingTime: endTime
//        )
//        skippedTimes.append(skippedTime)
//    }
//
//    // Start tracking
//    mutating func startTracking(startTime: Date, endTime: Date) {
//        let startingTime = SampleStartingTime(
//            startingTime: startTime,
//            endingTime: endTime
//        )
//        startingTimes.append(startingTime)
//    }
//
//    // Get total time spent
//    var totalTimeSpent: TimeInterval {
//        completedTimes.reduce(0) {
//            $0 + $1.endingTime.timeIntervalSince($1.startingTime)
//        }
//    }
//
//    // Get average completion time
//    var averageCompletionTime: TimeInterval {
//        guard !completedTimes.isEmpty else { return 0 }
//        return totalTimeSpent / Double(completedTimes.count)
//    }
//
//    // Get completion rate
//    var completionRate: Double {
//        guard !startingTimes.isEmpty else { return 0 }
//        return Double(completedTimes.count) / Double(startingTimes.count)
//    }
//}
//// Optional: You might want to add a formatted time string extension
//extension TimeInterval {
//    var formattedTimeString: String {
//        let hours = Int(self) / 3600
//        let minutes = Int(self) / 60 % 60
//        return "\(hours)h \(minutes)m"
//    }
//}
//// MARK: - Array Extension for Goal Management
//extension Array where Element == SampleGoal {
//    var active: [SampleGoal] {
//        self.filter { $0.isActive }.sorted {
//            $0.priority.rawValue > $1.priority.rawValue
//        }
//    }
//
//    var skipped: [SampleGoal] {
//        self.filter { $0.isSkipped }.sorted {
//            $0.priority.rawValue > $1.priority.rawValue
//        }
//    }
//
//    var completed: [SampleGoal] {
//        self.filter { !$0.isActive }.sorted { $0.endDate > $1.endDate }
//    }
//
//    //    func byCategory(_ category: SampleGoal.Category) -> [SampleGoal] {
//    //        self.filter { $0.category == category }
//    //    }
//    //
//    //    func byPriority(_ priority: SampleGoal.Priority) -> [SampleGoal] {
//    //        self.filter { $0.priority == priority }
//    //    }
//
//    var overdue: [SampleGoal] {
//        self.filter { $0.isOverdue && $0.isActive }
//    }
//
//    var dueThisWeek: [SampleGoal] {
//        self.filter { goal in
//            goal.isActive && goal.daysLeft <= 7 && goal.daysLeft >= 0
//        }
//    }
//}
//
//// Note: You'll need to add the isSkipped property to your Goal struct
//extension SampleGoal {
//    var isSkipped: Bool {
//        // Define your logic for what makes a goal "skipped"
//        // For example, if remaining tasks > 0 but end date has passed
//        return remaining > 0 && Date() > endDate
//    }
//}
//// MARK: - Weekly Data Model
//struct WeeklyGoalData: Identifiable {
//    let id: UUID
//    let title: String
//    let period: String
//    let weekdays: [WeekdayStatus]
//
//    init(title: String, period: String, weekdays: [WeekdayStatus]) {
//        self.id = UUID()
//        self.title = title
//        self.period = period
//        self.weekdays = weekdays
//    }
//}
//
//struct WeekdayStatus: Identifiable {
//    let id: UUID
//    let date: Date
//    let dayName: String
//    let status: Int  // 1 = completed, 2 = active, 3 = skipped
//
//    init(date: Date, status: Int) {
//        self.id = UUID()
//        self.date = date
//        self.dayName = date.formattedDayOfWeek
//        self.status = status
//    }
//}
//
//// MARK: - Array Extension for Weekly Data Extraction
//extension Array where Element == SampleGoal {
//    func getWeeklyData() -> [WeeklyGoalData] {
//        let calendar = Calendar.current
//        let currentWeekStart = Date().startOfWeek
//        let currentWeekEnd = Date().endOfWeek
//
//        return self.map { goal in
//            // Create all days of the current week
//            var weekdays: [WeekdayStatus] = []
//            var currentDate = currentWeekStart
//
//            while currentDate <= currentWeekEnd {
//                let status = getDayStatus(for: currentDate, goal: goal)
//                let weekday = WeekdayStatus(
//                    date: currentDate,
//                    status: status.rawValue
//                )
//                weekdays.append(weekday)
//                currentDate = calendar.date(
//                    byAdding: .day,
//                    value: 1,
//                    to: currentDate
//                )!
//            }
//
//            return WeeklyGoalData(
//                title: goal.title,
//                period:
//                    "\(currentWeekStart.formattedDate) - \(currentWeekEnd.formattedDate)",
//                weekdays: weekdays
//            )
//        }
//
//    }
//
//    private func getDayStatus(for date: Date, goal: SampleGoal) -> DayStatus {
//        let calendar = Calendar.current
//        let isToday = calendar.isDateInToday(date)
//
//        // Check if date has completed time
//        let hasCompleted = goal.completedTimes.contains { timeEntry in
//            calendar.isDate(date, inSameDayAs: timeEntry.startingTime)
//                || calendar.isDate(date, inSameDayAs: timeEntry.endingTime)
//        }
//
//        // Check if date has skipped time
//        let hasSkipped = goal.skippedTimes.contains { timeEntry in
//            calendar.isDate(date, inSameDayAs: timeEntry.startingTime)
//                || calendar.isDate(date, inSameDayAs: timeEntry.endingTime)
//        }
//
//        // Check if date has active time
//        let hasActive = goal.startingTimes.contains { timeEntry in
//            calendar.isDate(date, inSameDayAs: timeEntry.startingTime)
//                || calendar.isDate(date, inSameDayAs: timeEntry.endingTime)
//        }
//
//        // Determine status based on priority
//        if hasCompleted {
//            return .completed
//        } else if hasActive {
//            return .active
//        } else if hasSkipped {
//            return .skipped
//        } else {
//            return isToday ? .active : .notStarted
//        }
//    }
//}
//
//enum DayStatus: Int {
//    case completed = 1
//    case active = 2
//    case skipped = 3
//    case notStarted = 0
//}
//
////// You can also filter for specific goals
////let activeGoalsWeeklyData = sampleGoals
////    .filter { $0.isActive }
////    .getWeeklyData()
////
////let highPriorityWeeklyData = sampleGoals
////    .filter { $0.priority == .high }
////    .getWeeklyData()
//let sampleGoals = [
//    // Active Goals - High Priority
//    SampleGoal(
//        id: 1,
//        icon: "target",
//        title: "Complete SwiftUI Mastery",
//        description: "Finish all modules and build 3 real projects",
//        remaining: 3,
//        isActive: true,
//        color: "#AAFF23",
//        totalTasks: 12,
//        startDate: Date(),
//        endDate: Calendar.current.date(byAdding: .day, value: 14, to: Date())!,
//        priority: .high,
//        category: .education,
//        completedTimes: [
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -5,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -5,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -3,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -3,
//                    to: Date()
//                )!.addingTimeInterval(10800)  // 3 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -1,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -1,
//                    to: Date()
//                )!.addingTimeInterval(9000)  // 2.5 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: 0,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: 0,
//                    to: Date()
//                )!.addingTimeInterval(3600)  // 1 hour
//            ),
//        ],
//        skippedTimes: [
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -7,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -7,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -4,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -4,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//        ],
//        startingTimes: [
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -8,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -8,
//                    to: Date()
//                )!.addingTimeInterval(14400)  // 4 hours
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -2,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -2,
//                    to: Date()
//                )!.addingTimeInterval(5400)  // 1.5 hours
//            ),
//        ]
//    ),
//
//    SampleGoal(
//        id: 2,
//        icon: "dumbbell",
//        title: "Fitness Transformation",
//        description: "Lose 10kg and build muscle mass",
//        remaining: 5,
//        isActive: true,
//        color: "#5511AA",
//        totalTasks: 7,
//        startDate: Calendar.current.date(
//            byAdding: .day,
//            value: -30,
//            to: Date()
//        )!,
//        endDate: Calendar.current.date(byAdding: .day, value: 60, to: Date())!,
//        priority: .medium,
//        category: .health,
//        completedTimes: [
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -28,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -28,
//                    to: Date()
//                )!.addingTimeInterval(5400)  // 1.5 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -25,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -25,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -21,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -21,
//                    to: Date()
//                )!.addingTimeInterval(6300)  // 1.75 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -18,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -18,
//                    to: Date()
//                )!.addingTimeInterval(9000)  // 2.5 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -14,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -14,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -11,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -11,
//                    to: Date()
//                )!.addingTimeInterval(8100)  // 2.25 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -7,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -7,
//                    to: Date()
//                )!.addingTimeInterval(10800)  // 3 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -4,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -4,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -1,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -1,
//                    to: Date()
//                )!.addingTimeInterval(6300)  // 1.75 hours
//            ),
//        ],
//        skippedTimes: [
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -24,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -24,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -17,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -17,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -10,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -10,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -3,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -3,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//        ],
//        startingTimes: [
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -29,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -29,
//                    to: Date()
//                )!.addingTimeInterval(3600)  // 1 hour
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -22,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -22,
//                    to: Date()
//                )!.addingTimeInterval(4500)  // 1.25 hours
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -15,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -15,
//                    to: Date()
//                )!.addingTimeInterval(5400)  // 1.5 hours
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -8,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -8,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -2,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -2,
//                    to: Date()
//                )!.addingTimeInterval(3600)  // 1 hour
//            ),
//        ]
//    ),
//
//    // Active Goals - Medium Priority
//    SampleGoal(
//        id: 3,
//        icon: "book.closed",
//        title: "Reading Challenge 2024",
//        description: "Read one book every month",
//        remaining: 2,
//        isActive: true,
//        color: "#FFAAAA",
//        totalTasks: 10,
//        startDate: Calendar.current.date(
//            from: DateComponents(year: 2024, month: 1, day: 1)
//        )!,
//        endDate: Calendar.current.date(
//            from: DateComponents(year: 2024, month: 12, day: 31)
//        )!,
//        priority: .medium,
//        category: .personal,
//        completedTimes: [
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 5)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 10)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 15)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 20)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 3)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 8)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 12)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 18)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 22)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 28)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 3, day: 5)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 3, day: 12)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 3, day: 18)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 3, day: 25)
//                )!
//            ),
//        ],
//        skippedTimes: [
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 25)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 31)
//                )!
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 2)
//                )!
//            ),
//        ],
//        startingTimes: [
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 2)
//                )!
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 2, day: 2)
//                )!
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 3, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 3, day: 2)
//                )!
//            ),
//        ]
//    ),
//
//    // Completed Goals
//    SampleGoal(
//        id: 4,
//        icon: "graduationcap",
//        title: "University Degree",
//        description: "Complete Bachelor's in Computer Science",
//        remaining: 0,
//        isActive: false,
//        color: "#12FFBC",
//        totalTasks: 40,
//        startDate: Calendar.current.date(
//            from: DateComponents(year: 2020, month: 9, day: 1)
//        )!,
//        endDate: Calendar.current.date(
//            from: DateComponents(year: 2024, month: 6, day: 15)
//        )!,
//        priority: .critical,
//        category: .education,
//        completedTimes: [
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2020, month: 9, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 6, day: 15)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2021, month: 2, day: 15)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2021, month: 5, day: 20)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2022, month: 1, day: 10)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2022, month: 4, day: 15)
//                )!
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2023, month: 3, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2023, month: 6, day: 30)
//                )!
//            ),
//        ],
//        skippedTimes: [
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2021, month: 3, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2021, month: 4, day: 1)
//                )!
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2022, month: 7, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2022, month: 8, day: 15)
//                )!
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2023, month: 12, day: 15)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2024, month: 1, day: 15)
//                )!
//            ),
//        ],
//        startingTimes: [
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2020, month: 9, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2020, month: 9, day: 2)
//                )!
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2021, month: 9, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2021, month: 9, day: 5)
//                )!
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    from: DateComponents(year: 2022, month: 9, day: 1)
//                )!,
//                endingTime: Calendar.current.date(
//                    from: DateComponents(year: 2022, month: 9, day: 3)
//                )!
//            ),
//        ]
//    ),
//
//    SampleGoal(
//        id: 5,
//        icon: "car",
//        title: "Driving License",
//        description: "Get driver's license and practice driving",
//        remaining: 0,
//        isActive: false,
//        color: "#DDCA21",
//        totalTasks: 20,
//        startDate: Calendar.current.date(
//            byAdding: .month,
//            value: -2,
//            to: Date()
//        )!,
//        endDate: Calendar.current.date(
//            byAdding: .month,
//            value: -1,
//            to: Date()
//        )!,
//        priority: .medium,
//        category: .personal,
//        completedTimes: [
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -55,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -55,
//                    to: Date()
//                )!.addingTimeInterval(10800)  // 3 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -52,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -52,
//                    to: Date()
//                )!.addingTimeInterval(14400)  // 4 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -48,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -48,
//                    to: Date()
//                )!.addingTimeInterval(12600)  // 3.5 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -45,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -45,
//                    to: Date()
//                )!.addingTimeInterval(16200)  // 4.5 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -41,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -41,
//                    to: Date()
//                )!.addingTimeInterval(9000)  // 2.5 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -38,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -38,
//                    to: Date()
//                )!.addingTimeInterval(10800)  // 3 hours
//            ),
//            SampleCompletedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -35,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -35,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//        ],
//        skippedTimes: [
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -50,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -50,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -43,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -43,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//            SampleSkippedTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -37,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -37,
//                    to: Date()
//                )!.addingTimeInterval(86400)  // 1 day
//            ),
//        ],
//        startingTimes: [
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -58,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -58,
//                    to: Date()
//                )!.addingTimeInterval(3600)  // 1 hour
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -51,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -51,
//                    to: Date()
//                )!.addingTimeInterval(5400)  // 1.5 hours
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -44,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -44,
//                    to: Date()
//                )!.addingTimeInterval(7200)  // 2 hours
//            ),
//            SampleStartingTime(
//                startingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -40,
//                    to: Date()
//                )!,
//                endingTime: Calendar.current.date(
//                    byAdding: .day,
//                    value: -40,
//                    to: Date()
//                )!.addingTimeInterval(4500)  // 1.25 hours
//            ),
//        ]
//    ),
//]
