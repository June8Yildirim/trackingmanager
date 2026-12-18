//
//  HabitIntents.swift
//  HabitTracking
//
//  Siri, Shortcuts, Spotlight and the Action button:
//  "Log Drink Water in Habitizer", "I'm feeling stressed in Habitizer",
//  "How are my habits in Habitizer", "Start a focus session in Habitizer".
//

import AppIntents
import SwiftData
import WidgetKit

// MARK: - Habit entity

struct HabitEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Habit")
    static let defaultQuery = HabitEntityQuery()

    let id: UUID
    let name: String
    let icon: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: icon))
    }

    init(_ habit: Habit) {
        id = habit.id
        name = habit.name
        icon = habit.icon
    }
}

struct HabitEntityQuery: EntityStringQuery {
    @MainActor
    private func activeHabits() throws -> [Habit] {
        let activeStatus = HabitStatus.active
        return try ModelContainer.shared.mainContext.fetch(FetchDescriptor<Habit>(
            predicate: #Predicate { $0.status == activeStatus },
            sortBy: [SortDescriptor(\.name)]
        ))
    }

    @MainActor
    func entities(for identifiers: [UUID]) async throws -> [HabitEntity] {
        try activeHabits().filter { identifiers.contains($0.id) }.map(HabitEntity.init)
    }

    @MainActor
    func entities(matching string: String) async throws -> [HabitEntity] {
        try activeHabits()
            .filter { $0.name.localizedCaseInsensitiveContains(string) }
            .map(HabitEntity.init)
    }

    @MainActor
    func suggestedEntities() async throws -> [HabitEntity] {
        try activeHabits().map(HabitEntity.init)
    }
}

// MARK: - Log a habit

struct LogHabitIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Habit"
    static let description = IntentDescription("Marks a habit as done for today, or adds one to its count (a glass, a page…).")

    @Parameter(title: "Habit", requestValueDialog: "Which habit?")
    var habit: HabitEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Log \(\.$habit)")
    }

    init() {}

    init(habit: HabitEntity) {
        self.habit = habit
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = ModelContainer.shared.mainContext
        guard let model = HabitActions.habit(withID: habit.id.uuidString, in: context) else {
            return .result(dialog: "I couldn't find that habit.")
        }

        if HabitActions.isDone(model) {
            return .result(dialog: "\(model.name) is already done today. Nice work!")
        }

        switch model.type {
        case .boolean, .duration:
            HabitActions.markDone(model)
        default:
            HabitActions.quickLog(model)
        }
        try context.save()
        WidgetCenter.shared.reloadAllTimelines()

        let progress = HabitActions.progress(model)
        if HabitActions.isDone(model) {
            let streak = model.currentStreak >= 2 ? " That's a \(model.currentStreak)-day streak 🔥" : ""
            return .result(dialog: "Done: \(model.name).\(streak)")
        }
        let unit = model.unit.map { " \($0)" } ?? ""
        return .result(dialog: "Logged \(model.name): \(progress.value) of \(progress.target)\(unit).")
    }
}

// MARK: - Log mood

extension MoodType: nonisolated AppEnum {
    nonisolated static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Mood")
    nonisolated static let caseDisplayRepresentations: [MoodType: DisplayRepresentation] = [
        .ecstatic: "Ecstatic",
        .happy: "Happy",
        .content: "Content",
        .neutral: "Neutral",
        .tired: "Tired",
        .anxious: "Anxious",
        .sad: "Sad",
        .angry: "Angry",
        .sick: "Sick",
        .stressed: "Stressed",
        .productive: "Productive",
        .creative: "Creative",
        .relaxed: "Relaxed",
        .grateful: "Grateful",
        .loved: "Loved",
        .motivated: "Motivated",
        .overwhelmed: "Overwhelmed",
        .lonely: "Lonely",
        .proud: "Proud",
        .excited: "Excited",
        .peaceful: "Peaceful"
    ]
}

struct LogMoodIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Mood"
    static let description = IntentDescription("Logs how you're feeling today, with an optional note.")

    @Parameter(title: "Mood", requestValueDialog: "How are you feeling?")
    var mood: MoodType

    @Parameter(title: "Note", requestValueDialog: "Anything you'd like to add?")
    var note: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Log feeling \(\.$mood)") {
            \.$note
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = ModelContainer.shared.mainContext
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: Date())
        guard let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return .result(dialog: "Something went wrong.")
        }
        let trimmedNote = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanNote = (trimmedNote?.isEmpty ?? true) ? nil : trimmedNote

        let existing = try context.fetch(FetchDescriptor<Mood>(
            predicate: #Predicate { $0.moodDate >= dayStart && $0.moodDate < dayEnd }
        )).first

        if let existing {
            existing.moodType = mood
            if let cleanNote { existing.note = cleanNote }
            existing.updatedAt = Date()
        } else {
            context.insert(Mood(date: dayStart, moodType: mood, note: cleanNote))
        }
        try context.save()
        WidgetCenter.shared.reloadAllTimelines()

        return .result(dialog: "Logged \(mood.emoji) \(mood.name.lowercased()) for today.")
    }
}

// MARK: - Today's progress

struct TodayProgressIntent: AppIntent {
    static let title: LocalizedStringResource = "Today's Habit Progress"
    static let description = IntentDescription("Tells you how many of today's habits are done and what's left.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let activeStatus = HabitStatus.active
        let habits = try ModelContainer.shared.mainContext.fetch(FetchDescriptor<Habit>(
            predicate: #Predicate { $0.status == activeStatus },
            sortBy: [SortDescriptor(\.name)]
        )).filter { $0.isScheduledForDate(Date()) }

        guard !habits.isEmpty else {
            return .result(dialog: "You have no habits scheduled for today.")
        }
        let done = habits.filter { HabitActions.isDone($0) }
        let left = habits.filter { !HabitActions.isDone($0) }.map(\.name)

        if left.isEmpty {
            return .result(dialog: "All \(habits.count) habits are done today. Great job! 🎉")
        }
        let leftText = left.count <= 3
            ? left.formatted(.list(type: .and))
            : left.prefix(3).formatted(.list(type: .and)) + " and \(left.count - 3) more"
        return .result(dialog: "You've done \(done.count) of \(habits.count). Still to do: \(leftText).")
    }
}

// MARK: - Start a focus session

struct StartFocusIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Focus Session"
    static let description = IntentDescription("Starts the focus timer, optionally for a set number of minutes and a habit.")
    static let openAppWhenRun = true

    @Parameter(title: "Minutes")
    var minutes: Int?

    @Parameter(title: "Habit")
    var habit: HabitEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Start focus for \(\.$minutes) minutes on \(\.$habit)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.openFocusTimer()
        FocusSession.shared.startFromShortcut(minutes: minutes, habitID: habit?.id)
        return .result()
    }
}

// MARK: - Siri phrases

struct HabitShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogHabitIntent(),
            phrases: [
                "Log \(\.$habit) in \(.applicationName)",
                "Mark \(\.$habit) done in \(.applicationName)",
                "Log a habit in \(.applicationName)"
            ],
            shortTitle: "Log Habit",
            systemImageName: "checkmark.circle"
        )
        AppShortcut(
            intent: LogMoodIntent(),
            phrases: [
                "I'm feeling \(\.$mood) in \(.applicationName)",
                "Log my mood in \(.applicationName)",
                "Log mood in \(.applicationName)"
            ],
            shortTitle: "Log Mood",
            systemImageName: "heart"
        )
        AppShortcut(
            intent: TodayProgressIntent(),
            phrases: [
                "How are my habits in \(.applicationName)",
                "What's left today in \(.applicationName)",
                "\(.applicationName) progress"
            ],
            shortTitle: "Today's Progress",
            systemImageName: "chart.bar"
        )
        AppShortcut(
            intent: StartFocusIntent(),
            phrases: [
                "Start a focus session in \(.applicationName)",
                "Start focus in \(.applicationName)",
                "Start focus on \(\.$habit) in \(.applicationName)"
            ],
            shortTitle: "Start Focus",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: PauseFocusIntent(),
            phrases: [
                "Pause focus in \(.applicationName)",
                "Pause my focus session in \(.applicationName)"
            ],
            shortTitle: "Pause Focus",
            systemImageName: "pause.circle"
        )
        AppShortcut(
            intent: EndFocusIntent(),
            phrases: [
                "End focus in \(.applicationName)",
                "Stop my focus session in \(.applicationName)"
            ],
            shortTitle: "End Focus",
            systemImageName: "stop.circle"
        )
    }
}
