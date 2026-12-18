//
//  TodayHabitsWidget.swift
//  HabitWidgets
//
//  Home Screen and Lock Screen widget showing today's habits, with one-tap logging.
//

import SwiftUI
import WidgetKit
import AppIntents

// MARK: - Timeline

struct TodayEntry: TimelineEntry {
    let date: Date
    let snapshot: TodaySnapshot
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry {
        TodayEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        let snapshot = context.isPreview ? TodaySnapshot.placeholder : WidgetDataStore.loadToday()
        completion(TodayEntry(date: Date(), snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let now = Date()
        let entry = TodayEntry(date: now, snapshot: WidgetDataStore.loadToday(now: now))
        // Refresh just after midnight so a new day starts with a fresh list
        let calendar = Calendar.current
        let nextMidnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight.addingTimeInterval(60))))
    }
}

// MARK: - Widget

struct TodayHabitsWidget: Widget {
    let kind = "TodayHabitsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodayProvider()) { entry in
            TodayHabitsWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Today's Habits")
        .description("See what's left for today and tick habits off without opening the app.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline
        ])
    }
}

// MARK: - Views

struct TodayHabitsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TodayEntry

    private var snapshot: TodaySnapshot { entry.snapshot }

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        case .accessoryInline:
            Text(snapshot.totalCount == 0 ? "No habits today" : "\(snapshot.doneCount) of \(snapshot.totalCount) habits done")
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        default:
            largeView
        }
    }

    // MARK: Lock Screen

    private var circularView: some View {
        Gauge(value: Double(snapshot.doneCount), in: 0...Double(max(1, snapshot.totalCount))) {
            Image(systemName: "checkmark")
        } currentValueLabel: {
            Text("\(snapshot.doneCount)")
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .widgetURL(URL(string: "habittracking://today"))
    }

    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label("\(snapshot.doneCount)/\(snapshot.totalCount) habits", systemImage: "checkmark.circle")
                .font(.headline)
                .widgetAccentable()
            if let next = snapshot.nextHabit {
                Text("Next: \(next.name)")
                    .font(.caption)
                    .lineLimit(1)
            } else if snapshot.totalCount > 0 {
                Text("All done for today 🎉")
                    .font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(URL(string: "habittracking://today"))
    }

    // MARK: Home Screen

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 8) {
            ProgressRing(done: snapshot.doneCount, total: snapshot.totalCount)
                .frame(width: 56, height: 56)
            Spacer(minLength: 0)
            if snapshot.totalCount == 0 {
                Text("No habits today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if let next = snapshot.nextHabit {
                Text("Next")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(next.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
            } else {
                Text("All done 🎉")
                    .font(.subheadline.weight(.semibold))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .widgetURL(URL(string: "habittracking://today"))
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(spacing: 6) {
                ProgressRing(done: snapshot.doneCount, total: snapshot.totalCount)
                    .frame(width: 64, height: 64)
                Text("Today")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            habitList(limit: 3)
        }
    }

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today")
                        .font(.headline)
                    Text("\(snapshot.doneCount) of \(snapshot.totalCount) done")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                ProgressRing(done: snapshot.doneCount, total: snapshot.totalCount)
                    .frame(width: 40, height: 40)
            }
            habitList(limit: 6)
            Spacer(minLength: 0)
            moodRow
        }
    }

    @ViewBuilder
    private func habitList(limit: Int) -> some View {
        if snapshot.habits.isEmpty {
            Text("No habits scheduled for today.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(snapshot.habits.prefix(limit)) { habit in
                    HabitWidgetRow(habit: habit)
                }
                if snapshot.habits.count > limit {
                    Text("+\(snapshot.habits.count - limit) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var moodRow: some View {
        Link(destination: URL(string: "habittracking://mood")!) {
            HStack {
                if let emoji = snapshot.moodEmoji {
                    Text("Today's mood \(emoji)")
                } else {
                    Label("How are you feeling? Log your mood", systemImage: "heart")
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .font(.caption)
            .padding(8)
            .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: 10))
        }
    }
}

/// A habit row with a tappable check button (or a link into the app for timed habits).
struct HabitWidgetRow: View {
    let habit: WidgetHabit

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: habit.icon)
                .font(.caption)
                .foregroundStyle(Ink.nearest(toHex: habit.colorHex).color)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 0) {
                Text(habit.name)
                    .font(.caption.weight(.medium))
                    .strikethrough(habit.isDone)
                    .foregroundStyle(habit.isDone ? .secondary : .primary)
                    .lineLimit(1)
                if let progress = habit.progressText, !habit.isDone {
                    Text(progress)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 4)

            if habit.canQuickLog {
                Button(intent: ToggleHabitIntent(habitID: habit.id)) {
                    checkIcon
                }
                .buttonStyle(.plain)
                .accessibilityLabel(habit.isDone ? "Mark \(habit.name) as not done" : "Log \(habit.name)")
            } else {
                Link(destination: URL(string: "habittracking://today")!) {
                    Image(systemName: habit.isDone ? "checkmark.circle.fill" : "play.circle")
                        .font(.title3)
                        .foregroundStyle(Ink.nearest(toHex: habit.colorHex).color)
                }
                .accessibilityLabel("Open \(habit.name) timer")
            }
        }
    }

    private var checkIcon: some View {
        let symbol: String
        if habit.isDone {
            symbol = "checkmark.circle.fill"
        } else if habit.progressText != nil {
            symbol = "plus.circle"
        } else {
            symbol = "circle"
        }
        return Image(systemName: symbol)
            .font(.title3)
            .foregroundStyle(Ink.nearest(toHex: habit.colorHex).color)
            .contentTransition(.symbolEffect(.replace))
    }
}

struct ProgressRing: View {
    let done: Int
    let total: Int

    private var fraction: Double {
        total > 0 ? Double(done) / Double(total) : 0
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(.fill.tertiary, lineWidth: 6)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(done)/\(total)")
                .font(.caption.weight(.bold))
                .minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(done) of \(total) habits done")
    }
}

// MARK: - Previews

#Preview(as: .systemMedium) {
    TodayHabitsWidget()
} timeline: {
    TodayEntry(date: .now, snapshot: .placeholder)
}

#Preview(as: .systemLarge) {
    TodayHabitsWidget()
} timeline: {
    TodayEntry(date: .now, snapshot: .placeholder)
}

#Preview(as: .accessoryRectangular) {
    TodayHabitsWidget()
} timeline: {
    TodayEntry(date: .now, snapshot: .placeholder)
}
