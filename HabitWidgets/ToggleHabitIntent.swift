//
//  ToggleHabitIntent.swift
//  HabitWidgets
//
//  Runs when a habit's button is tapped in the widget.
//

import AppIntents
import SwiftData
import WidgetKit

struct ToggleHabitIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Habit"
    static let description = IntentDescription("Marks a habit as done for today, or adds one to its count.")
    static let isDiscoverable = false

    @Parameter(title: "Habit ID")
    var habitID: String

    init() {}

    init(habitID: String) {
        self.habitID = habitID
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let container = WidgetDataStore.container else { return .result() }
        let context = ModelContext(container)
        if let habit = HabitActions.habit(withID: habitID, in: context) {
            HabitActions.quickLog(habit)
            try context.save()
        }
        // Redraw right away so the tap shows (audit H-04)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
