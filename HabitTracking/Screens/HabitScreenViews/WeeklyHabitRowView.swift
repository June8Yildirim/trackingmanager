//
//  WeeklyHabitRowView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//
//  Home's "This week" section: weekly habits as compact cards in a sideways row.
//  Each card shows how many times the habit is done this week against its goal, and
//  a strip of day chips to tick off the day you actually did it.
//

import SwiftUI
import SwiftData

/// The sideways row of weekly habit cards (one list row on Home).
struct WeeklyHabitsCarousel: View {
    let habits: [Habit]
    let today: Date

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(habits) { habit in
                    WeeklyHabitCard(habit: habit, today: today)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollClipDisabled()
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
}

/// One weekly habit: icon and name, "2 of 3 this week", a progress line and the day chips.
struct WeeklyHabitCard: View {
    let habit: Habit
    let today: Date

    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tickFeedback = 0

    private var calendar: Calendar { .current }
    private var ink: Color { habit.swiftUIColor }

    private struct Day: Identifiable {
        let date: Date
        let isScheduled: Bool
        let isDone: Bool
        let isSkipped: Bool
        let isToday: Bool
        let isFuture: Bool
        var id: Date { date }
    }

    private var days: [Day] {
        let start = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let now = calendar.startOfDay(for: Date())
        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            let day = calendar.startOfDay(for: date)
            return Day(date: day,
                       isScheduled: habit.isScheduledForDate(day),
                       isDone: HabitActions.isDone(habit, on: day),
                       isSkipped: HabitActions.isSkipped(habit, on: day),
                       isToday: calendar.isDate(day, inSameDayAs: now),
                       isFuture: day > now)
        }
    }

    /// How many times a week the habit asks for: its picked days, or "3× a week", or once.
    private var weeklyGoal: Int {
        let picked = habit.customFrequencyDays?.count ?? 0
        if picked > 0 { return picked }
        // "3 days" / "3 times" means three times a week; "50 pages" is an amount, so once a week
        let unit = (habit.unit ?? "").lowercased()
        let countsTimes = unit.isEmpty || ["day", "days", "time", "times", "x"].contains(unit)
        if habit.type == .periodic, countsTimes, (1...7).contains(habit.targetValue) { return habit.targetValue }
        return 1
    }

    var body: some View {
        let days = days
        let done = days.filter(\.isDone).count
        let goal = max(weeklyGoal - days.filter(\.isSkipped).count, 1)
        let isComplete = done >= goal

        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: habit.icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ink)
                    .frame(width: 34, height: 34)
                    .background(ink.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                Text(habit.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                    .lineLimit(1)
                Spacer(minLength: 4)
                if isComplete {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .background(ink, in: Circle())
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityLabel("Done this week")
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(done)")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold).monospacedDigit())
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                    .contentTransition(.numericText(value: Double(done)))
                Text("of \(goal) this week")
                    .font(.footnote)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
            }

            progressLine(Double(min(done, goal)) / Double(goal))

            HStack(spacing: 0) {
                ForEach(days) { day in
                    dayChip(day)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .frame(width: 264)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.cardBackground(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(ink.opacity(isComplete ? 0.12 : 0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(ink.opacity(isComplete ? 0.45 : 0.18), lineWidth: 1)
                )
        }
        .animation(reduceMotion ? nil : .snappy, value: done)
        .sensoryFeedback(.selection, trigger: tickFeedback)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(habit.name), \(done) of \(goal) this week")
    }

    private func progressLine(_ fraction: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(ink.opacity(0.14))
                Capsule()
                    .fill(ink.gradient)
                    .frame(width: max(fraction > 0 ? 6 : 0, proxy.size.width * fraction))
            }
        }
        .frame(height: 5)
        .accessibilityHidden(true)
    }

    /// A day of the week: tap a due day (today or earlier) to tick it off or undo it.
    @ViewBuilder
    private func dayChip(_ day: Day) -> some View {
        let letter = String(day.date.formatted(.dateTime.weekday(.narrow)))
        let canTap = day.isScheduled && !day.isFuture && !day.isSkipped
        Button {
            HabitActions.toggleDone(habit, on: day.date.addingTimeInterval(12 * 3600))
            try? modelContext.save()
            tickFeedback += 1
        } label: {
            VStack(spacing: 5) {
                Text(letter)
                    .font(.caption2.weight(day.isToday ? .bold : .regular))
                    .foregroundStyle(day.isToday ? ink : Color.textSecondary(for: colorScheme))
                ZStack {
                    if day.isDone {
                        Circle().fill(ink)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(.white)
                    } else if day.isSkipped {
                        Circle().strokeBorder(ink.opacity(0.3), style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
                        Image(systemName: "minus")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(ink.opacity(0.5))
                    } else if day.isScheduled {
                        Circle().strokeBorder(ink.opacity(day.isFuture ? 0.25 : 0.55),
                                              lineWidth: day.isToday ? 2.5 : 1.5)
                    } else {
                        Circle().fill(Color.textSecondary(for: colorScheme).opacity(0.35))
                            .frame(width: 4, height: 4)
                    }
                }
                .frame(width: 24, height: 24)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!canTap)
        .accessibilityLabel(day.date.formatted(.dateTime.weekday(.wide)))
        .accessibilityValue(day.isDone ? "Done" : day.isSkipped ? "Skipped" : day.isScheduled ? (day.isFuture ? "Coming up" : "Not done") : "Not due")
        .accessibilityHint(canTap ? (day.isDone ? "Double-tap to undo" : "Double-tap to mark done") : "")
    }
}
