//
//  WidgetDataStore.swift
//  HabitWidgets
//
//  Reads today's habits from the shared SwiftData store and turns them into widget snapshots.
//

import Foundation
import SwiftData

struct WidgetHabit: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let colorHex: String
    let isDone: Bool
    let canQuickLog: Bool
    /// e.g. "3/8 glasses"; nil for yes/no habits
    let progressText: String?
    let streak: Int
}

struct TodaySnapshot {
    let habits: [WidgetHabit]
    let moodEmoji: String?

    var doneCount: Int { habits.filter(\.isDone).count }
    var totalCount: Int { habits.count }
    var nextHabit: WidgetHabit? { habits.first { !$0.isDone } }

    static let empty = TodaySnapshot(habits: [], moodEmoji: nil)

    static let placeholder = TodaySnapshot(habits: [
        WidgetHabit(id: "1", name: "Meditate", icon: "leaf.fill", colorHex: "#34C759", isDone: true, canQuickLog: true, progressText: nil, streak: 12),
        WidgetHabit(id: "2", name: "Drink Water", icon: "drop.fill", colorHex: "#007AFF", isDone: false, canQuickLog: true, progressText: "5/8 glasses", streak: 4),
        WidgetHabit(id: "3", name: "Read", icon: "book.fill", colorHex: "#5856D6", isDone: false, canQuickLog: true, progressText: nil, streak: 7),
        WidgetHabit(id: "4", name: "Exercise", icon: "figure.run", colorHex: "#FF3B30", isDone: false, canQuickLog: false, progressText: "0/30 min", streak: 2)
    ], moodEmoji: "😊")
}

enum WidgetDataStore {
    /// One container per widget process; the widget never syncs with iCloud itself.
    static let container: ModelContainer? = try? SharedStore.makeContainer(cloudKit: false)

    static func loadToday(now: Date = Date()) -> TodaySnapshot {
        guard let container else { return .empty }
        let context = ModelContext(container)
        let calendar = Calendar.current

        let activeStatus = HabitStatus.active
        let habits = (try? context.fetch(FetchDescriptor<Habit>(
            predicate: #Predicate { $0.status == activeStatus },
            sortBy: [SortDescriptor(\.name)]
        ))) ?? []

        let items = habits
            .filter { isDueToday($0, now: now) }
            .map { habit -> WidgetHabit in
                let progress = HabitActions.progress(habit, on: now)
                let unit = habit.unit.map { " \($0)" } ?? ""
                return WidgetHabit(
                    id: habit.id.uuidString,
                    name: habit.name,
                    icon: habit.icon,
                    colorHex: habit.colorHex,
                    isDone: HabitActions.isDone(habit, on: now),
                    canQuickLog: HabitActions.supportsQuickLog(habit),
                    progressText: habit.type == .boolean ? nil : "\(progress.value)/\(progress.target)\(unit)",
                    streak: habit.currentStreak
                )
            }
            // Still to do first, then done
            .sorted { !$0.isDone && $1.isDone }

        let dayStart = calendar.startOfDay(for: now)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? now
        var moodDescriptor = FetchDescriptor<Mood>(
            predicate: #Predicate { $0.moodDate >= dayStart && $0.moodDate < dayEnd },
            sortBy: [SortDescriptor(\.moodDate, order: .reverse)]
        )
        moodDescriptor.fetchLimit = 1
        let mood = (try? context.fetch(moodDescriptor))?.first

        return TodaySnapshot(habits: items, moodEmoji: mood?.moodType.emoji)
    }

    /// Same rule as reminders: habits without a usable schedule show every day.
    private static func isDueToday(_ habit: Habit, now: Date) -> Bool {
        switch habit.frequency {
        case .weekly, .custom:
            if (habit.customFrequencyDays ?? []).isEmpty { return true }
        case .monthly:
            if habit.monthlyDay == nil { return true }
        case .daily:
            break
        }
        return habit.isScheduledForDate(now)
    }
}
