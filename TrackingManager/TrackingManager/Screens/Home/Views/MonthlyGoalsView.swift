//
//  monthlyGoalsView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-26.
//

import SwiftUI

struct MonthlyGoalsView: View {
    var body: some View {
        MonthlyCalendarView()
    }
}

#Preview {
    MonthlyGoalsView()
}

// MARK: - Array Extension for Monthly Data with DayStatus enum
extension Array where Element == SampleGoal {
    func getMonthlyData() -> [MonthlyGoalData] {
        let calendar = Calendar.current
        let currentMonthStart = Date().startOfMonth
        let currentMonthEnd = Date().endOfMonth

        return self.map { goal in
            // Create all days of the current month
            var days: [DailyStatus] = []
            var currentDate = currentMonthStart

            while currentDate <= currentMonthEnd {
                let status = getDayStatus(for: currentDate, goal: goal)
                let day = DailyStatus(date: currentDate, status: status)
                days.append(day)
                currentDate = calendar.date(
                    byAdding: .day,
                    value: 1,
                    to: currentDate
                )!
            }

            return MonthlyGoalData(
                title: goal.title,
                period: "\(currentMonthStart.formattedMonthYear)",
                days: days
            )
        }
    }

    func getMonthDays() -> [Date] {
        let calendar = Calendar.current
        let currentMonthStart = Date().startOfMonth
        let currentMonthEnd = Date().endOfMonth

        var currentDate = currentMonthStart
        var monthDays: [Date] = []

        while currentDate <= currentMonthEnd {
            monthDays.append(currentDate)

            guard
                let nextDate = calendar.date(
                    byAdding: .day,
                    value: 1,
                    to: currentDate
                )
            else {
                break
            }
            currentDate = nextDate
        }

        return monthDays
    }
    private func getDayStatus(for date: Date, goal: SampleGoal) -> DayStatus {
        let calendar = Calendar.current
        let isToday = calendar.isDateInToday(date)

        // Check if date has completed time
        let hasCompleted = goal.completedTimes.contains { timeEntry in
            calendar.isDate(date, inSameDayAs: timeEntry.startingTime)
                || calendar.isDate(date, inSameDayAs: timeEntry.endingTime)
        }

        // Check if date has skipped time
        let hasSkipped = goal.skippedTimes.contains { timeEntry in
            calendar.isDate(date, inSameDayAs: timeEntry.startingTime)
                || calendar.isDate(date, inSameDayAs: timeEntry.endingTime)
        }

        // Check if date has active time
        let hasActive = goal.startingTimes.contains { timeEntry in
            calendar.isDate(date, inSameDayAs: timeEntry.startingTime)
                || calendar.isDate(date, inSameDayAs: timeEntry.endingTime)
        }

        // Determine status based on priority using the enum
        if hasCompleted {
            return .completed
        } else if hasActive {
            return .active
        } else if hasSkipped {
            return .skipped
        } else {
            return isToday ? .active : .notStarted
        }
    }
}

// MARK: - Updated Monthly Data Models using DayStatus enum
struct MonthlyGoalData: Identifiable {
    let id: UUID
    let title: String
    let period: String
    let days: [DailyStatus]

    init(title: String, period: String, days: [DailyStatus]) {
        self.id = UUID()
        self.title = title
        self.period = period
        self.days = days
    }
}

struct DailyStatus: Identifiable {
    let id: UUID
    let date: Date
    let dayName: String
    let dayOfMonth: String
    let status: DayStatus

    init(date: Date, status: DayStatus) {
        self.id = UUID()
        self.date = date
        self.dayName = date.formattedDayOfWeek
        self.dayOfMonth = date.formattedDayOfMonth
        self.status = status
    }
}

// MARK: - Helper Extensions for DayStatus enum
extension DayStatus {
    var emoji: String {
        switch self {
        case .completed: return "✅"
        case .active: return "🟡"
        case .skipped: return "⏭️"
        case .notStarted: return "⚪️"
        }
    }

    var text: String {
        switch self {
        case .completed: return "Completed"
        case .active: return "Active"
        case .skipped: return "Skipped"
        case .notStarted: return "Not Started"
        }
    }

    var color: Color {
        switch self {
        case .completed: return .green
        case .active: return .orange
        case .skipped: return .red
        case .notStarted: return .gray
        }
    }
}

// SwiftUI View using the enum
struct MonthlyCalendarView: View {
    @Environment(\.colorScheme) private var colorScheme
    let monthlyData: [MonthlyGoalData] = sampleGoals.getMonthlyData()

    var body: some View {
        List(monthlyData) { goal in
            PrimaryCardStyle {
                VStack(alignment: .leading) {
                    Text(goal.title)
                        .font(.headline)
                    Text(goal.period)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    // Monthly grid
                    LazyVGrid(
                        columns: Array(
                            repeating: GridItem(.flexible()),
                            count: 7
                        ),
                        spacing: 4
                    ) {
                        ForEach(goal.days) { day in
                            DayCell(day: day)
                        }
                    }
                }
            }
            .listRowBackground(Color.backgroundPrimary(for: colorScheme))
            .background(Color.clear)
        }
        .listStyle(.plain)
    }
}

struct DayCell: View {
    let day: DailyStatus

    var body: some View {
        VStack(spacing: 2) {
            Text(day.dayOfMonth)
                .font(.caption)
            Text(day.status.emoji)
                .font(.subheadline)
        }
        .frame(width: 30, height: 30)
        .padding(5)
        .background(day.status.color.opacity(0.2))
        .cornerRadius(6)
        .padding(5)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(day.status.color, lineWidth: 1)
        )
    }
}
//
//// Filtering examples using the enum
//let completedDays = monthlyData.flatMap { $0.days }.filter { $0.status == .completed }
//let activeDays = monthlyData.flatMap { $0.days }.filter { $0.status == .active }
//
//// Counting by status
//let statusCounts = monthlyData.flatMap { $0.days }.reduce(into: [DayStatus: Int]()) { counts, day in
//    counts[day.status, default: 0] += 1
//}
//
