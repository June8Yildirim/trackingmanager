//
//  HabitStreakWidget.swift
//  HabitWidgets
//
//  One habit's streak and history. Touch and hold the widget → Edit Widget to pick the habit;
//  until then it follows the habit with the longest running streak.
//

import AppIntents
import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Choosing the habit

struct WidgetHabitChoice: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Habit")
    static let defaultQuery = WidgetHabitChoiceQuery()

    let id: String
    let name: String
    let icon: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: icon))
    }
}

struct WidgetHabitChoiceQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [WidgetHabitChoice] {
        WidgetDataStore.habitChoices().filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [WidgetHabitChoice] { WidgetDataStore.habitChoices() }
}

struct ChooseHabitIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Choose Habit"
    static let description = IntentDescription("Pick the habit this widget shows.")

    @Parameter(title: "Habit")
    var habit: WidgetHabitChoice?
}

// MARK: - Data

enum StreakDay { case done, missed, off }

struct StreakSnapshot {
    let id: String
    let name: String
    let icon: String
    let colorHex: String
    let streak: Int
    let best: Int
    let usedFreeze: Bool
    let isDoneToday: Bool
    let isDueToday: Bool
    let canQuickLog: Bool
    /// Whole weeks, oldest first, seven days each; days still to come are nil.
    let weeks: [[StreakDay?]]

    var color: Color { Ink.nearest(toHex: colorHex).color }

    static var placeholder: StreakSnapshot {
        let weeks = (0..<WidgetDataStore.streakWeeks).map { week in
            (0..<7).map { day -> StreakDay? in
                if week == WidgetDataStore.streakWeeks - 1, day > 3 { return nil }
                return (week * 5 + day * 3) % 11 == 0 && week < 12 ? .missed : .done
            }
        }
        return StreakSnapshot(id: "1", name: "Morning Walk", icon: "figure.walk", colorHex: "#34C759", streak: 24, best: 31,
                              usedFreeze: false, isDoneToday: true, isDueToday: true, canQuickLog: true, weeks: weeks)
    }
}

extension WidgetDataStore {
    static let streakWeeks = 16

    static func habitChoices() -> [WidgetHabitChoice] {
        guard let container else { return [] }
        let context = ModelContext(container)
        return ((try? HabitActions.activeHabits(in: context)) ?? []).map {
            WidgetHabitChoice(id: $0.id.uuidString, name: $0.name, icon: $0.icon)
        }
    }

    /// The chosen habit, or the longest running streak when none is chosen (or it was removed).
    static func loadStreak(habitID: String?, now: Date = Date(), container: ModelContainer? = container) -> StreakSnapshot? {
        guard let container else { return nil }
        let context = ModelContext(container)
        let habits = (try? HabitActions.activeHabits(in: context)) ?? []
        guard let habit = habits.first(where: { $0.id.uuidString == habitID })
                ?? habits.max(by: { $0.currentStreak < $1.currentStreak }) else { return nil }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let result = habit.calculateStreak(asOf: now)
        let records = habit.completions ?? []
        let done = Set(records.filter { $0.status == .completed }.map { calendar.startOfDay(for: $0.date) })
        let skipped = Set(records.filter { $0.status == .skipped }.map { calendar.startOfDay(for: $0.date) })

        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let weeks = (0..<streakWeeks).map { week in
            (0..<7).map { weekday -> StreakDay? in
                guard let day = calendar.date(byAdding: .day, value: (week - streakWeeks + 1) * 7 + weekday, to: thisWeek),
                      day <= today else { return nil }
                if done.contains(day) { return .done }
                // Today isn't missed yet
                return habit.isOnSchedule(day) && !skipped.contains(day) && day < today ? .missed : .off
            }
        }
        return StreakSnapshot(id: habit.id.uuidString, name: habit.name, icon: habit.icon, colorHex: habit.colorHex,
                              streak: result.current, best: max(habit.longestStreak, result.current),
                              usedFreeze: result.freezeUsedThisWeek,
                              isDoneToday: done.contains(today),
                              isDueToday: habit.isScheduledForDate(now) && !skipped.contains(today),
                              canQuickLog: HabitActions.supportsQuickLog(habit), weeks: weeks)
    }
}

// MARK: - Widget

struct StreakEntry: TimelineEntry {
    let date: Date
    let snapshot: StreakSnapshot?
}

struct StreakProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> StreakEntry { StreakEntry(date: Date(), snapshot: .placeholder) }

    func snapshot(for configuration: ChooseHabitIntent, in context: Context) async -> StreakEntry {
        StreakEntry(date: Date(), snapshot: context.isPreview ? .placeholder : WidgetDataStore.loadStreak(habitID: configuration.habit?.id))
    }

    func timeline(for configuration: ChooseHabitIntent, in context: Context) async -> Timeline<StreakEntry> {
        .untilMidnight(StreakEntry(date: Date(), snapshot: WidgetDataStore.loadStreak(habitID: configuration.habit?.id)))
    }
}

struct HabitStreakWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "HabitStreakWidget", intent: ChooseHabitIntent.self, provider: StreakProvider()) { entry in
            HabitStreakWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Habit Streak")
        .description("One habit's streak and history. Edit the widget to choose the habit.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct HabitStreakWidgetView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    let entry: StreakEntry
    var family: WidgetFamily?

    var body: some View {
        Group {
            if let snapshot = entry.snapshot {
                content(snapshot)
            } else {
                Text("Add a habit to see its streak.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .widgetURL(WidgetLink.today)
    }

    @ViewBuilder
    private func content(_ s: StreakSnapshot) -> some View {
        switch family ?? widgetFamily {
        case .accessoryInline:
            Label("\(s.name): \(days(s.streak))", systemImage: "flame.fill")
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: s.icon).font(.caption).widgetAccentable()
                    Text("\(s.streak)").font(.title3.bold()).minimumScaleFactor(0.6)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(s.name): \(days(s.streak)) streak")
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Label(s.name, systemImage: s.icon).font(.headline).lineLimit(1).widgetAccentable()
                Label("\(days(s.streak)) in a row", systemImage: "flame.fill").font(.caption)
                Text(status(s)).font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .systemMedium:
            HStack(spacing: 14) {
                summary(s).frame(width: 118)
                heatmap(s)
            }
        default:
            summary(s)
        }
    }

    private func summary(_ s: StreakSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Image(systemName: s.icon).font(.headline).foregroundStyle(s.color).widgetAccentable()
                Spacer()
                tick(s)
            }
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(s.streak)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
                Text(s.streak == 1 ? "day" : "days").font(.subheadline).foregroundStyle(.secondary)
            }
            .lineLimit(1)
            Text(s.name).font(.subheadline.weight(.semibold)).lineLimit(1)
            Text(status(s)).font(.caption2).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func tick(_ s: StreakSnapshot) -> some View {
        let icon = Image(systemName: s.isDoneToday ? "checkmark.circle.fill" : "circle")
            .font(.title2)
            .foregroundStyle(s.color)
            .contentTransition(.symbolEffect(.replace))
        if s.isDoneToday {
            icon.accessibilityLabel("Done today")
        } else if s.isDueToday, s.canQuickLog {
            Button(intent: ToggleHabitIntent(habitID: s.id)) { icon }
                .buttonStyle(.plain)
                .accessibilityLabel("Log \(s.name)")
        }
    }

    private func heatmap(_ s: StreakSnapshot) -> some View {
        HStack(spacing: 3) {
            ForEach(s.weeks.indices, id: \.self) { week in
                VStack(spacing: 3) {
                    ForEach(0..<7, id: \.self) { day in
                        RoundedRectangle(cornerRadius: 2.5)
                            .fill(fill(s.weeks[week][day], color: s.color))
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .widgetAccentable()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last \(s.weeks.count) weeks: done on \(s.weeks.joined().filter { $0 == .done }.count) days")
    }

    private func fill(_ day: StreakDay?, color: Color) -> Color {
        switch day {
        case .done: color
        case .missed: color.opacity(0.32)
        case .off: color.opacity(0.09)
        case nil: .clear
        }
    }

    private func status(_ s: StreakSnapshot) -> String {
        if s.isDoneToday { return s.streak >= s.best ? "Best run yet" : "Done today" }
        if s.usedFreeze { return "Saved by a streak freeze" }
        return s.isDueToday ? "Due today" : "Rest day"
    }

    private func days(_ count: Int) -> String { count == 1 ? "1 day" : "\(count) days" }
}

#Preview(as: .systemMedium) {
    HabitStreakWidget()
} timeline: {
    StreakEntry(date: .now, snapshot: .placeholder)
}
