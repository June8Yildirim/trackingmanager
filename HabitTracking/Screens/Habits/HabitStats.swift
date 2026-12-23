//
//  HabitStats.swift
//  HabitTracking
//
//  Read-only numbers and labels for the Habits tab and the habit detail screen:
//  schedule text, done days, completion rate, and the tab's filter/sort/group options.
//

import SwiftUI
import SwiftData
import WidgetKit

extension Habit {
    /// "Daily · 8 glasses", "Mon, Wed, Fri · 20 minutes", "Monthly on the 1st".
    var scheduleText: String {
        var parts: [String] = []
        switch frequency {
        case .daily:
            parts.append("Daily")
        case .weekly, .custom:
            let days = (customFrequencyDays ?? []).sorted { ($0.rawValue + 5) % 7 < ($1.rawValue + 5) % 7 } // Monday first
            if days.isEmpty {
                parts.append(type == .periodic && targetValue > 1 ? "\(targetValue)× a week" : "Weekly")
            } else if days.count == 7 {
                parts.append("Daily")
            } else if Set(days.map(\.rawValue)) == [2, 3, 4, 5, 6] {
                parts.append("Weekdays")
            } else if Set(days.map(\.rawValue)) == [1, 7] {
                parts.append("Weekends")
            } else {
                let symbols = Calendar.current.shortWeekdaySymbols
                parts.append(days.map { symbols[$0.rawValue - 1] }.joined(separator: ", "))
            }
        case .monthly:
            if let monthlyDay {
                let ordinal = NumberFormatter()
                ordinal.numberStyle = .ordinal
                parts.append("Monthly on the \(ordinal.string(from: NSNumber(value: monthlyDay)) ?? "\(monthlyDay)")")
            } else {
                parts.append("Monthly")
            }
        }
        if type != .boolean, type != .periodic || frequency == .daily {
            parts.append("\(targetValue) \(unit ?? "")".trimmingCharacters(in: .whitespaces))
        }
        return parts.joined(separator: " · ")
    }

    /// Start of every day with a completed check-in.
    var doneDays: Set<Date> {
        let calendar = Calendar.current
        return Set((completions ?? []).filter { $0.status == .completed }.map { calendar.startOfDay(for: $0.date) })
    }

    var totalDone: Int { doneDays.count }

    /// Start of every deliberately skipped day (F-02). Skipped days are never due.
    var skippedDays: Set<Date> {
        let calendar = Calendar.current
        return Set((completions ?? []).filter { $0.status == .skipped }.map { calendar.startOfDay(for: $0.date) })
    }

    /// On the habit's schedule and not skipped.
    func isDueDay(_ day: Date, skipped: Set<Date>? = nil) -> Bool {
        isOnSchedule(day) && !(skipped ?? skippedDays).contains(Calendar.current.startOfDay(for: day))
    }

    /// Share of scheduled days in the last `days` days (since the habit started) that were done.
    /// Habits with no fixed days (e.g. "3× a week") count done days against the target per week.
    func completionRate(lastDays days: Int = 30, doneDays done: Set<Date>? = nil) -> Double? {
        let calendar = Calendar.current
        let done = done ?? doneDays
        let skipped = skippedDays
        let today = calendar.startOfDay(for: Date())
        let start = max(calendar.startOfDay(for: startDate),
                        calendar.date(byAdding: .day, value: -(days - 1), to: today) ?? today)
        guard start <= today else { return nil }
        var scheduled = 0, hit = 0
        var day = start
        while day <= today {
            if isOnSchedule(day), !skipped.contains(day) || done.contains(day) {
                scheduled += 1
                if done.contains(day) { hit += 1 }
            }
            day = calendar.date(byAdding: .day, value: 1, to: day) ?? today.addingTimeInterval(86_400)
        }
        if scheduled == 0 {
            // No fixed days: compare against N times a week
            let span = (calendar.dateComponents([.day], from: start, to: today).day ?? 0) + 1
            let expected = Double(max(1, targetValue)) * Double(span) / 7
            let doneInSpan = done.filter { $0 >= start && $0 <= today }.count
            return expected > 0 ? min(1, Double(doneInSpan) / expected) : nil
        }
        return Double(hit) / Double(scheduled)
    }

    var isActiveStatus: Bool { status == .active || status == .disactive }
}

// MARK: - Habits tab options

enum HabitListFilter: String, CaseIterable, Identifiable {
    case active, paused, archived
    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    func includes(_ habit: Habit) -> Bool {
        switch self {
        case .active: habit.isActiveStatus
        case .paused: habit.status == .paused
        case .archived: habit.status == .archived || habit.status == .completed
        }
    }
}

enum HabitListSort: String, CaseIterable, Identifiable {
    case custom, name, streak, completion, newest
    var id: String { rawValue }
    var title: String {
        switch self {
        case .custom: "My order"
        case .name: "Name"
        case .streak: "Streak"
        case .completion: "Completion"
        case .newest: "Newest"
        }
    }
}

enum HabitListGrouping: String, CaseIterable, Identifiable {
    case category, tag, none
    var id: String { rawValue }
    var title: String {
        switch self {
        case .category: "Category"
        case .tag: "Tag"
        case .none: "None"
        }
    }
}

/// One section of the habit list (a category, a tag, or everything).
struct HabitGroup: Identifiable {
    let id: String
    let title: String?
    let icon: String
    let habits: [Habit]
}

/// One habit's figures, worked out once per render of the list.
struct HabitSnapshot {
    let doneDays: Set<Date>
    let rate: Double?

    init(_ habit: Habit) {
        let done = habit.doneDays
        doneDays = done
        rate = habit.completionRate(lastDays: 30, doneDays: done)
    }
}

enum HabitOrdering {
    static func sorted(_ habits: [Habit], by sort: HabitListSort, snapshots: [UUID: HabitSnapshot]) -> [Habit] {
        switch sort {
        case .custom:
            return habits.sorted {
                let a = $0.sortOrder == 0 ? Int.max : $0.sortOrder
                let b = $1.sortOrder == 0 ? Int.max : $1.sortOrder
                return a != b ? a < b : $0.createdAt < $1.createdAt
            }
        case .name:
            return habits.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .streak:
            return habits.sorted { ($0.currentStreak, $0.longestStreak) > ($1.currentStreak, $1.longestStreak) }
        case .completion:
            return habits.sorted { (snapshots[$0.id]?.rate ?? -1) > (snapshots[$1.id]?.rate ?? -1) }
        case .newest:
            return habits.sorted { $0.createdAt > $1.createdAt }
        }
    }

    /// Writes 1, 2, 3… in the given order so "My order" sticks.
    static func renumber(_ habits: [Habit]) {
        for (index, habit) in habits.enumerated() where habit.sortOrder != index + 1 {
            habit.sortOrder = index + 1
        }
    }
}

// MARK: - Colors

/// Keeps habits in different colours, so charts can tell them apart.
@MainActor
enum HabitColors {
    /// Handed out in this order: neighbours are far apart in hue.
    private static let order: [Ink] = [.sky, .tangerine, .violet, .fern, .rose, .marigold, .teal,
                                       .tomato, .indigo, .moss, .berry, .clay, .slate]
    private static let doneKey = "habitColors.distinct.v1"

    /// `preferred` if no habit has it yet, else a free colour, else (more habits than colours) the least used.
    static func pick(preferred hex: String? = nil, avoiding habits: [Habit]) -> Ink {
        var uses: [Ink: Int] = [:]
        for habit in habits where habit.isActiveStatus { uses[Ink.nearest(toHex: habit.colorHex), default: 0] += 1 }
        if let hex {
            let ink = Ink.nearest(toHex: hex)
            if uses[ink] == nil { return ink }
        }
        return order.enumerated().min { (uses[$0.element] ?? 0, $0.offset) < (uses[$1.element] ?? 0, $1.offset) }!.element
    }

    /// Once: habits sharing a colour get their own. The oldest keeps it. Colours picked later are left alone.
    static func separateOnce(in context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: doneKey) else { return }
        let habits = ((try? context.fetch(FetchDescriptor<Habit>())) ?? [])
            .filter(\.isActiveStatus)
            .sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
        // Nothing yet (say, iCloud still loading): try again next launch
        guard !habits.isEmpty else { return }

        var seen = Set<Ink>()
        var settled: [Habit] = [], sharing: [Habit] = []
        for habit in habits {
            if seen.insert(Ink.nearest(toHex: habit.colorHex)).inserted { settled.append(habit) } else { sharing.append(habit) }
        }
        for habit in sharing {
            habit.colorHex = pick(avoiding: settled).hex
            habit.updatedAt = Date()
            settled.append(habit)
        }
        do {
            try context.save()
            UserDefaults.standard.set(true, forKey: doneKey)
            if !sharing.isEmpty { WidgetCenter.shared.reloadAllTimelines() }
        } catch {
            context.rollback()
        }
    }
}

// MARK: - Actions shared by the list and the detail screen

@MainActor
enum HabitManagement {
    static func setStatus(_ status: HabitStatus, for habit: Habit, context: ModelContext) {
        habit.status = status
        if status == .active { habit.updateStreak() }
        habit.updatedAt = Date()
        try? context.save()
        refresh()
    }

    @discardableResult
    static func duplicate(_ habit: Habit, context: ModelContext) -> Habit {
        let copy = Habit(name: "\(habit.name) copy", habitDescription: habit.habitDescription,
                         category: habit.category, frequency: habit.frequency, type: habit.type,
                         targetValue: habit.targetValue, unit: habit.unit,
                         colorHex: HabitColors.pick(avoiding: (try? context.fetch(FetchDescriptor<Habit>())) ?? []).hex,
                         icon: habit.icon)
        copy.status = .active
        copy.customFrequencyDays = habit.customFrequencyDays
        copy.monthlyDay = habit.monthlyDay
        copy.isReminderEnabled = habit.isReminderEnabled
        copy.reminderTime = habit.reminderTime
        copy.sortOrder = habit.sortOrder == 0 ? 0 : habit.sortOrder + 1
        context.insert(copy)
        try? context.save()
        refresh()
        return copy
    }

    static func delete(_ habit: Habit, context: ModelContext) {
        context.delete(habit)
        try? context.save()
        refresh()
    }

    private static func refresh() {
        Task { await NotificationManager.shared.refreshAll() }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
