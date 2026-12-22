//
//  WeekWidget.swift
//  HabitWidgets
//
//  How the week is going: one bar per day, filled by the share of habits done.
//

import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Data

struct WidgetWeekDay: Identifiable {
    let date: Date
    let done: Int
    let due: Int
    var id: Date { date }
    var fraction: Double { due > 0 ? min(1, Double(done) / Double(due)) : (done > 0 ? 1 : 0) }
}

struct WeekSnapshot {
    let days: [WidgetWeekDay]
    let today: Date

    /// Up to today, so the numbers don't look worse early in the week.
    private var soFar: [WidgetWeekDay] { days.filter { $0.date <= today } }
    var done: Int { soFar.reduce(0) { $0 + $1.done } }
    var due: Int { soFar.reduce(0) { $0 + max($1.due, $1.done) } }
    var perfectDays: Int { soFar.filter { $0.due > 0 && $0.done >= $0.due }.count }

    static var placeholder: WeekSnapshot {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let done = [5, 6, 4, 6, 3, 0, 0]
        return WeekSnapshot(days: done.enumerated().map { index, count in
            WidgetWeekDay(date: calendar.date(byAdding: .day, value: index - 4, to: today) ?? today, done: count, due: 6)
        }, today: today)
    }
}

extension WidgetDataStore {
    static func loadWeek(now: Date = Date(), container: ModelContainer? = container) -> WeekSnapshot {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let start = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let dates = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
        guard let container else { return WeekSnapshot(days: dates.map { WidgetWeekDay(date: $0, done: 0, due: 0) }, today: today) }

        let context = ModelContext(container)
        let habits = (try? HabitActions.activeHabits(in: context)) ?? []
        var done = [Date: Int](), due = [Date: Int]()
        for habit in habits {
            var status = [Date: CompletionStatus]()
            for record in habit.completions ?? [] where record.date >= start {
                status[calendar.startOfDay(for: record.date)] = record.status
            }
            for day in dates {
                if status[day] == .completed { done[day, default: 0] += 1 }
                // Skipped days aren't due, as in the app's reports
                if habit.isOnSchedule(day), status[day] != .skipped { due[day, default: 0] += 1 }
            }
        }
        return WeekSnapshot(days: dates.map { WidgetWeekDay(date: $0, done: done[$0] ?? 0, due: due[$0] ?? 0) }, today: today)
    }
}

// MARK: - Widget

struct WeekEntry: TimelineEntry {
    let date: Date
    let snapshot: WeekSnapshot
}

struct WeekProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeekEntry { WeekEntry(date: Date(), snapshot: .placeholder) }

    func getSnapshot(in context: Context, completion: @escaping (WeekEntry) -> Void) {
        completion(WeekEntry(date: Date(), snapshot: context.isPreview ? .placeholder : WidgetDataStore.loadWeek()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeekEntry>) -> Void) {
        completion(.untilMidnight(WeekEntry(date: Date(), snapshot: WidgetDataStore.loadWeek())))
    }
}

struct WeekWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WeekWidget", provider: WeekProvider()) { entry in
            WeekWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("This Week")
        .description("How much you've done each day this week.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

struct WeekWidgetView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    let entry: WeekEntry
    var family: WidgetFamily?

    private var snapshot: WeekSnapshot { entry.snapshot }

    var body: some View {
        content.widgetURL(WidgetLink.reports)
    }

    @ViewBuilder
    private var content: some View {
        switch family ?? widgetFamily {
        case .accessoryRectangular:
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(snapshot.done)/\(snapshot.due)").font(.headline).minimumScaleFactor(0.7).lineLimit(1)
                    Text("this week").font(.caption2)
                }
                bars(labels: false, radius: 2)
            }
        case .systemMedium:
            HStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 2) {
                    title
                    Spacer(minLength: 0)
                    Text(perfectText).font(.caption).foregroundStyle(.secondary)
                }
                .frame(width: 104, alignment: .leading)
                bars(labels: true, radius: 5)
            }
        default:
            VStack(alignment: .leading, spacing: 10) {
                title
                bars(labels: true, radius: 4)
            }
        }
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("This week").font(.caption).foregroundStyle(.secondary)
            Text("\(snapshot.done) of \(snapshot.due)")
                .font(.system(.title3, design: .rounded).bold())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: \(snapshot.done) of \(snapshot.due) habits done so far")
    }

    private var perfectText: String {
        switch snapshot.perfectDays {
        case 0: "Every tick counts"
        case 1: "1 perfect day"
        default: "\(snapshot.perfectDays) perfect days"
        }
    }

    private func bars(labels: Bool, radius: CGFloat) -> some View {
        HStack(spacing: labels ? 5 : 3) {
            ForEach(snapshot.days) { day in
                let isToday = Calendar.current.isDate(day.date, inSameDayAs: snapshot.today)
                VStack(spacing: 4) {
                    GeometryReader { proxy in
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: radius)
                                .fill(Color.accent.opacity(day.date > snapshot.today ? 0.08 : 0.2))
                            RoundedRectangle(cornerRadius: radius)
                                .fill(Color.accent)
                                .frame(height: proxy.size.height * day.fraction)
                                .widgetAccentable()
                        }
                    }
                    if labels {
                        Text(day.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption2.weight(isToday ? .bold : .regular))
                            .foregroundStyle(isToday ? .primary : .secondary)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))): \(day.done) of \(day.due)")
            }
        }
    }
}

#Preview(as: .systemMedium) {
    WeekWidget()
} timeline: {
    WeekEntry(date: .now, snapshot: .placeholder)
}
