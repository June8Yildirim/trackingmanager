//
//  HabitHeatmapView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

/// The last seven days as a single strip of day ticks: filled in the habit's color when done,
/// outlined for the day being shown.
struct HabitHeatmapView: View {
    let habit: Habit
    var endDate: Date = Date()
    var cellSize: CGFloat = 12
    var spacing: CGFloat = 4
    @Environment(\.colorScheme) private var colorScheme

    private struct Day: Identifiable {
        let id: Int
        let date: Date
        let isDone: Bool
    }

    private var days: [Day] {
        let calendar = Calendar.current
        let completedDays = Set((habit.completions ?? [])
            .filter { $0.status == .completed }
            .map { calendar.startOfDay(for: $0.date) })
        let end = calendar.startOfDay(for: endDate)
        return (-6...0).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: end) else { return nil }
            return Day(id: offset, date: day, isDone: completedDays.contains(day))
        }
    }

    var body: some View {
        let days = days
        HStack(spacing: spacing) {
            ForEach(days) { day in
                RoundedRectangle(cornerRadius: 3)
                    .fill(day.isDone ? habit.swiftUIColor : habit.swiftUIColor.opacity(0.15))
                    .overlay {
                        if day.id == 0 && !day.isDone {
                            RoundedRectangle(cornerRadius: 3)
                                .strokeBorder(habit.swiftUIColor.opacity(0.7), lineWidth: 1)
                        }
                    }
                    .frame(width: cellSize, height: cellSize)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Done \(days.filter(\.isDone).count) of the last 7 days")
    }
}
