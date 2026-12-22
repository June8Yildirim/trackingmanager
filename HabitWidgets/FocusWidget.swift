//
//  FocusWidget.swift
//  HabitWidgets
//
//  Timed habits with their minutes so far. Tapping one opens the app and starts focusing on it.
//

import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Data

struct WidgetTimedHabit: Identifiable {
    let id: String
    let name: String
    let icon: String
    let colorHex: String
    let minutes: Int
    let target: Int

    var color: Color { Ink.nearest(toHex: colorHex).color }
    var fraction: Double { target > 0 ? Double(minutes) / Double(target) : 0 }
    var isDone: Bool { minutes >= target }
}

struct FocusSnapshot {
    /// Today's timed habits, still to do first.
    let habits: [WidgetTimedHabit]

    static let placeholder = FocusSnapshot(habits: [
        WidgetTimedHabit(id: "1", name: "Read", icon: "book.fill", colorHex: "#5856D6", minutes: 10, target: 20),
        WidgetTimedHabit(id: "2", name: "Meditate", icon: "leaf.fill", colorHex: "#30B0C7", minutes: 0, target: 10),
        WidgetTimedHabit(id: "3", name: "Study", icon: "graduationcap.fill", colorHex: "#FF9500", minutes: 45, target: 45)
    ])
}

extension WidgetDataStore {
    static func loadFocus(now: Date = Date(), container: ModelContainer? = container) -> FocusSnapshot {
        guard let container else { return FocusSnapshot(habits: []) }
        let context = ModelContext(container)
        let habits = (try? HabitActions.activeHabits(in: context)) ?? []
        let timed = habits
            .filter { $0.type == .duration && $0.isScheduledForDate(now) && !HabitActions.isSkipped($0, on: now) }
            .map { habit in
                let progress = HabitActions.progress(habit, on: now)
                return WidgetTimedHabit(id: habit.id.uuidString, name: habit.name, icon: habit.icon, colorHex: habit.colorHex,
                                        minutes: progress.value, target: progress.target)
            }
        return FocusSnapshot(habits: timed.filter { !$0.isDone } + timed.filter(\.isDone))
    }
}

// MARK: - Widget

struct FocusEntry: TimelineEntry {
    let date: Date
    let snapshot: FocusSnapshot
}

struct FocusProvider: TimelineProvider {
    func placeholder(in context: Context) -> FocusEntry { FocusEntry(date: Date(), snapshot: .placeholder) }

    func getSnapshot(in context: Context, completion: @escaping (FocusEntry) -> Void) {
        completion(FocusEntry(date: Date(), snapshot: context.isPreview ? .placeholder : WidgetDataStore.loadFocus()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FocusEntry>) -> Void) {
        completion(.untilMidnight(FocusEntry(date: Date(), snapshot: WidgetDataStore.loadFocus())))
    }
}

struct FocusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "FocusWidget", provider: FocusProvider()) { entry in
            FocusWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Focus")
        .description("Start the focus timer on a timed habit with one tap.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}

struct FocusWidgetView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    let entry: FocusEntry
    var family: WidgetFamily?

    /// The habit a tap starts. Nil when there's none left: the tap just opens the timer.
    private var next: WidgetTimedHabit? { entry.snapshot.habits.first { !$0.isDone } }
    private var nextURL: URL { next.map { WidgetLink.focus(on: $0.id) } ?? WidgetLink.focus }

    var body: some View {
        content.widgetURL(nextURL)
    }

    @ViewBuilder
    private var content: some View {
        switch family ?? widgetFamily {
        case .accessoryCircular:
            Gauge(value: min(1, next?.fraction ?? 0)) {
                Text("Focus")
            } currentValueLabel: {
                Image(systemName: next?.icon ?? "timer")
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .accessibilityLabel(next.map { "Focus on \($0.name)" } ?? "Open the focus timer")
        case .systemMedium:
            if entry.snapshot.habits.isEmpty { small } else { list }
        default:
            small
        }
    }

    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            WidgetRing(fraction: next?.fraction ?? 0, color: next?.color ?? .accent) {
                Image(systemName: "play.fill")
                    .font(.title3)
                    .foregroundStyle(next?.color ?? .accent)
            }
            .frame(width: 62, height: 62)
            Spacer(minLength: 0)
            Text(next?.name ?? "Start focus").font(.subheadline.weight(.semibold)).lineLimit(1)
            Text(next.map { "\($0.minutes) of \($0.target) min" }
                 ?? (entry.snapshot.habits.isEmpty ? "Open the timer" : "Timed habits done 🎉"))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens Habitizer and starts the timer")
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(entry.snapshot.habits.prefix(3)) { habit in
                Link(destination: habit.isDone ? WidgetLink.focus : WidgetLink.focus(on: habit.id)) {
                    HStack(spacing: 10) {
                        WidgetRing(fraction: habit.fraction, color: habit.color, lineWidth: 3.5) {
                            Image(systemName: habit.icon).font(.caption2).foregroundStyle(habit.color)
                        }
                        .frame(width: 34, height: 34)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(habit.name).font(.subheadline.weight(.medium)).foregroundStyle(Color.primary).lineLimit(1)
                            Text("\(habit.minutes) of \(habit.target) min").font(.caption2).foregroundStyle(Color.secondary)
                        }
                        Spacer(minLength: 4)
                        Image(systemName: habit.isDone ? "checkmark.circle.fill" : "play.circle.fill")
                            .font(.title2)
                            .foregroundStyle(habit.color)
                    }
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(habit.isDone ? "\(habit.name), done" : "Focus on \(habit.name), \(habit.minutes) of \(habit.target) minutes")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview(as: .systemMedium) {
    FocusWidget()
} timeline: {
    FocusEntry(date: .now, snapshot: .placeholder)
}
