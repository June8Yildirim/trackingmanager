//
//  MoodWeatherWidget.swift
//  HabitWidgets
//
//  Today's mood as weather. Before a mood is logged it asks, and one tap on a face logs it.
//

import AppIntents
import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Data

struct WidgetMoodDay: Identifiable {
    let date: Date
    let emoji: String?
    let weather: MoodWeather?
    var id: Date { date }
}

struct MoodSnapshot {
    let name: String?
    /// The last seven days, oldest first; today is last.
    let days: [WidgetMoodDay]

    var today: WidgetMoodDay? { days.last }
    var weather: MoodWeather? { today?.weather }

    static var placeholder: MoodSnapshot {
        let types: [MoodType] = [.content, .tired, .neutral, .happy, .excited, .relaxed, .happy]
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return MoodSnapshot(name: MoodType.happy.name, days: types.enumerated().map { index, type in
            WidgetMoodDay(date: calendar.date(byAdding: .day, value: index - 6, to: today) ?? today,
                          emoji: type.emoji, weather: type.weather)
        })
    }
}

extension WidgetDataStore {
    static func loadMood(now: Date = Date(), container: ModelContainer? = container) -> MoodSnapshot {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let dates = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0 - 6, to: today) }
        guard let container, let first = dates.first else {
            return MoodSnapshot(name: nil, days: dates.map { WidgetMoodDay(date: $0, emoji: nil, weather: nil) })
        }
        let context = ModelContext(container)
        let moods = (try? context.fetch(FetchDescriptor<Mood>(predicate: #Predicate { $0.moodDate >= first }))) ?? []
        func mood(on day: Date) -> Mood? { moods.first { calendar.isDate($0.moodDate, inSameDayAs: day) } }
        return MoodSnapshot(name: mood(on: today)?.displayName, days: dates.map { day in
            let mood = mood(on: day)
            return WidgetMoodDay(date: day, emoji: mood?.displayEmoji, weather: mood?.moodType.weather)
        })
    }
}

/// Logs today's mood from a face in the widget.
struct LogMoodFromWidgetIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Mood"
    static let isDiscoverable = false

    @Parameter(title: "Mood")
    var mood: String

    init() {}
    init(_ mood: MoodType) { self.mood = mood.rawValue }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let type = MoodType(rawValue: mood), let container = WidgetDataStore.container else { return .result() }
        try WidgetDataStore.logMoodIfNeeded(type, in: container)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

extension WidgetDataStore {
    /// The faces only show while nothing is logged, so a mood already there (from the app or
    /// another device, before the widget redrew) is never replaced.
    static func logMoodIfNeeded(_ type: MoodType, in container: ModelContainer, now: Date = Date()) throws {
        let context = ModelContext(container)
        let start = Calendar.current.startOfDay(for: now)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? now
        let logged = try context.fetchCount(FetchDescriptor<Mood>(predicate: #Predicate { $0.moodDate >= start && $0.moodDate < end }))
        guard logged == 0 else { return }
        context.insert(Mood(date: start, moodType: type, note: nil))
        try context.save()
    }
}

// MARK: - Widget

struct MoodEntry: TimelineEntry {
    let date: Date
    let snapshot: MoodSnapshot
}

struct MoodProvider: TimelineProvider {
    func placeholder(in context: Context) -> MoodEntry { MoodEntry(date: Date(), snapshot: .placeholder) }

    func getSnapshot(in context: Context, completion: @escaping (MoodEntry) -> Void) {
        completion(MoodEntry(date: Date(), snapshot: context.isPreview ? .placeholder : WidgetDataStore.loadMood()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MoodEntry>) -> Void) {
        completion(.untilMidnight(MoodEntry(date: Date(), snapshot: WidgetDataStore.loadMood())))
    }
}

struct MoodWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MoodWeatherWidget", provider: MoodProvider()) { entry in
            MoodWeatherWidgetView(entry: entry)
                .containerBackground(for: .widget) { MoodWeatherBackground(weather: entry.snapshot.weather) }
        }
        .configurationDisplayName("Mood Weather")
        .description("Your mood as today's weather. Tap a face to log how you feel.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}

struct MoodWeatherBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    let weather: MoodWeather?

    var body: some View {
        ZStack {
            AppTheme.page(colorScheme)
            if let weather {
                LinearGradient(colors: [weather.color.opacity(0.42), weather.color.opacity(0.14)],
                               startPoint: .topTrailing, endPoint: .bottomLeading)
            }
        }
    }
}

struct MoodWeatherWidgetView: View {
    @Environment(\.widgetFamily) private var widgetFamily
    let entry: MoodEntry
    var family: WidgetFamily?

    private var snapshot: MoodSnapshot { entry.snapshot }
    /// One face per kind of weather, best to hardest.
    private static let faces: [MoodType] = [.ecstatic, .happy, .neutral, .tired, .sad]

    var body: some View {
        content.widgetURL(WidgetLink.mood)
    }

    @ViewBuilder
    private var content: some View {
        switch family ?? widgetFamily {
        case .accessoryInline:
            if let weather = snapshot.weather {
                Label("\(weather.name) day", systemImage: weather.symbol).privacySensitive()
            } else {
                Label("Log your mood", systemImage: "face.smiling")
            }
        case .accessoryRectangular: rectangular
        case .systemMedium: medium
        default: small
        }
    }

    @ViewBuilder
    private var rectangular: some View {
        if let weather = snapshot.weather {
            VStack(alignment: .leading, spacing: 2) {
                Label("\(weather.name) day", systemImage: weather.symbol)
                    .font(.headline)
                    .widgetAccentable()
                Text(weather.message(for: entry.date))
                    .font(.caption)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .privacySensitive()
        } else {
            VStack(alignment: .leading, spacing: 2) {
                Label("Today's weather?", systemImage: "face.smiling")
                    .font(.headline)
                    .widgetAccentable()
                Text("Tap to log your mood").font(.caption)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private var small: some View {
        if let weather = snapshot.weather {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    symbol(weather, size: 34)
                    Spacer()
                    Text(snapshot.today?.emoji ?? "").font(.title2)
                }
                Spacer(minLength: 0)
                heading(weather)
                Text(weather.message(for: entry.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("How's today?")
                    .font(.system(.headline, design: .serif))
                Spacer(minLength: 0)
                HStack(spacing: 0) { ForEach(Self.faces.prefix(3)) { face($0) } }
                HStack(spacing: 0) { ForEach(Self.faces.suffix(2)) { face($0) } }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    private var medium: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let weather = snapshot.weather {
                HStack(spacing: 12) {
                    symbol(weather, size: 32)
                    VStack(alignment: .leading, spacing: 1) {
                        heading(weather)
                        Text(weather.message(for: entry.date))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    Text(snapshot.today?.emoji ?? "").font(.title)
                }
            } else {
                Text("How's today?")
                    .font(.system(.headline, design: .serif))
                HStack(spacing: 0) { ForEach(Self.faces) { face($0) } }
            }
            Spacer(minLength: 0)
            weekStrip
        }
    }

    private func symbol(_ weather: MoodWeather, size: CGFloat) -> some View {
        Image(systemName: weather.symbol)
            .font(.system(size: size))
            .foregroundStyle(weather.color)
            .widgetAccentable()
            .accessibilityHidden(true)
    }

    private func heading(_ weather: MoodWeather) -> some View {
        Text("\(weather.name) day")
            .font(.system(.title3, design: .serif).weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .accessibilityLabel("\(weather.name) day. Mood: \(snapshot.name ?? "")")
    }

    private func face(_ type: MoodType) -> some View {
        Button(intent: LogMoodFromWidgetIntent(type)) {
            Text(type.emoji)
                .font(.title2)
                .frame(maxWidth: .infinity, minHeight: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Log \(type.name)")
    }

    private var weekStrip: some View {
        HStack(spacing: 0) {
            ForEach(snapshot.days) { day in
                VStack(spacing: 3) {
                    Text(day.date.formatted(.dateTime.weekday(.narrow)))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    if let weather = day.weather {
                        Image(systemName: weather.symbol)
                            .font(.footnote)
                            .foregroundStyle(weather.color)
                            .frame(height: 18)
                            .widgetAccentable()
                    } else {
                        Circle().fill(.tertiary).frame(width: 5, height: 5).frame(height: 18)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))): \(day.weather?.name ?? "no mood")")
            }
        }
    }
}

#Preview(as: .systemMedium) {
    MoodWeatherWidget()
} timeline: {
    MoodEntry(date: .now, snapshot: .placeholder)
}
