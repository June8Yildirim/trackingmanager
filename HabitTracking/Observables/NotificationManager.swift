//
//  NotificationManager.swift
//  HabitTracking
//
//  Habit reminders and the daily mood check-in.
//
//  Reminders are scheduled as one-off notifications for the next few days (not repeating ones),
//  so a habit that's already done today, or a mood that's already logged, gets no reminder.
//  The schedule is rebuilt whenever the app opens or goes to the background.
//

import Foundation
import SwiftData
import UserNotifications
import WidgetKit

@MainActor
final class NotificationManager: NSObject {
    static let shared = NotificationManager()

    // Identifiers
    private static let habitPrefix = "habit-reminder-"
    private static let moodPrefix = "mood-reminder-"
    private static let recapPrefix = "weekly-recap-"
    static let recapCategory = "WEEKLY_RECAP"
    static let habitCategory = "HABIT_REMINDER"
    static let habitQuickCategory = "HABIT_REMINDER_QUICK"
    static let moodCategory = "MOOD_REMINDER"
    static let doneAction = "HABIT_DONE"
    private static let habitIDKey = "habitID"

    /// iOS keeps at most 64 pending notifications per app; leave room for the Pomodoro timer.
    private static let notificationBudget = 60
    private static let maxDaysAhead = 7

    // Mood check-in settings (shared with the Mood screen through @AppStorage)
    static let moodReminderEnabledKey = "moodReminderEnabled"
    static let moodReminderMinutesKey = "moodReminderMinutes"   // minutes after midnight
    static let defaultMoodReminderMinutes = 20 * 60              // 8 PM
    static let weeklyRecapEnabledKey = "weeklyRecapEnabled"
    /// Sunday at 7 PM
    private static let recapWeekday = 1
    private static let recapHour = 19

    private var modelContainer: ModelContainer?

    private override init() {}

    // MARK: - Setup

    func setup(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        let done = UNNotificationAction(identifier: Self.doneAction, title: "Mark as Done", options: [])
        center.setNotificationCategories([
            UNNotificationCategory(identifier: Self.habitQuickCategory, actions: [done], intentIdentifiers: []),
            UNNotificationCategory(identifier: Self.habitCategory, actions: [], intentIdentifiers: []),
            UNNotificationCategory(identifier: Self.moodCategory, actions: [], intentIdentifiers: []),
            UNNotificationCategory(identifier: Self.recapCategory, actions: [], intentIdentifiers: [])
        ])
    }

    /// Asks for permission if it hasn't been decided yet. Returns whether notifications are allowed.
    @discardableResult
    func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        default:
            return false
        }
    }

    // MARK: - Scheduling

    /// Rebuilds all habit and mood reminders from the current data.
    func refreshAll() async {
        guard let container = modelContainer else { return }
        let center = UNUserNotificationCenter.current()

        let settings = await center.notificationSettings()
        let allowed = [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus)

        // Remove only our own reminders (leave the Pomodoro timer alone)
        let pending = await center.pendingNotificationRequests()
        let ours = pending.map(\.identifier).filter {
            $0.hasPrefix(Self.habitPrefix) || $0.hasPrefix(Self.moodPrefix) || $0.hasPrefix(Self.recapPrefix)
        }
        center.removePendingNotificationRequests(withIdentifiers: ours)
        guard allowed else { return }

        let context = ModelContext(container)
        let activeStatus = HabitStatus.active
        let habits = (try? context.fetch(FetchDescriptor<Habit>(
            predicate: #Predicate { $0.status == activeStatus }
        ))) ?? []
        // Paused and archived habits don't remind
        let reminderHabits = habits.filter {
            $0.isReminderEnabled && $0.reminderTime != nil && ($0.status == .active || $0.status == .disactive)
        }

        let moodEnabled = UserDefaults.standard.bool(forKey: Self.moodReminderEnabledKey)
        let calendar = Calendar.current
        let now = Date()
        var requests: [UNNotificationRequest] = []

        // Weekly recap: always the next Sunday evening, using one slot of the budget
        if UserDefaults.standard.bool(forKey: Self.weeklyRecapEnabledKey),
           let fireDate = calendar.nextDate(after: now,
                                            matching: DateComponents(hour: Self.recapHour, minute: 0, weekday: Self.recapWeekday),
                                            matchingPolicy: .nextTime) {
            requests.append(recapRequest(fireDate: fireDate, now: now, habits: habits, context: context, calendar: calendar))
        }

        let reminderCount = reminderHabits.count + (moodEnabled ? 1 : 0)
        guard reminderCount > 0 else {
            for request in requests { try? await center.add(request) }
            return
        }

        // Spread the budget: fewer days ahead when there are many reminders
        let budget = Self.notificationBudget - requests.count
        let daysAhead = max(1, min(Self.maxDaysAhead, budget / reminderCount))

        for offset in 0..<daysAhead {
            guard let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: now)) else { continue }

            for habit in reminderHabits {
                guard let time = habit.reminderTime,
                      isDue(habit, on: day),
                      let fireDate = combine(day: day, time: time, calendar: calendar),
                      fireDate > now,
                      !(offset == 0 && HabitActions.isDone(habit, on: day)) else { continue }
                requests.append(habitRequest(habit, fireDate: fireDate, calendar: calendar))
            }

            if moodEnabled,
               let fireDate = calendar.date(byAdding: .minute, value: moodReminderMinutes, to: day),
               fireDate > now,
               !(offset == 0 && hasMood(on: day, context: context)) {
                requests.append(moodRequest(fireDate: fireDate, calendar: calendar))
            }
        }

        for request in requests.prefix(Self.notificationBudget) {
            try? await center.add(request)
        }
    }

    private var moodReminderMinutes: Int {
        let stored = UserDefaults.standard.object(forKey: Self.moodReminderMinutesKey) as? Int
        return stored ?? Self.defaultMoodReminderMinutes
    }

    /// Habits without a usable schedule (e.g. weekly with no days picked) get a daily reminder.
    private func isDue(_ habit: Habit, on day: Date) -> Bool {
        switch habit.frequency {
        case .weekly, .custom:
            if (habit.customFrequencyDays ?? []).isEmpty { return true }
        case .monthly:
            if habit.monthlyDay == nil { return true }
        case .daily:
            break
        }
        return habit.isScheduledForDate(day)
    }

    private func hasMood(on day: Date, context: ModelContext) -> Bool {
        let start = Calendar.current.startOfDay(for: day)
        guard let end = Calendar.current.date(byAdding: .day, value: 1, to: start) else { return false }
        var descriptor = FetchDescriptor<Mood>(predicate: #Predicate { $0.moodDate >= start && $0.moodDate < end })
        descriptor.fetchLimit = 1
        return ((try? context.fetchCount(descriptor)) ?? 0) > 0
    }

    private func combine(day: Date, time: Date, calendar: Calendar) -> Date? {
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: parts.hour ?? 9, minute: parts.minute ?? 0, second: 0, of: day)
    }

    private func habitRequest(_ habit: Habit, fireDate: Date, calendar: Calendar) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = habit.name
        content.body = reminderBody(for: habit)
        content.sound = .default
        content.categoryIdentifier = HabitActions.supportsQuickLog(habit) && habit.type == .boolean
            ? Self.habitQuickCategory : Self.habitCategory
        content.userInfo = [Self.habitIDKey: habit.id.uuidString]
        content.threadIdentifier = "habits"

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let day = calendar.dateComponents([.year, .month, .day], from: fireDate)
        let id = "\(Self.habitPrefix)\(habit.id.uuidString)-\(day.year ?? 0)-\(day.month ?? 0)-\(day.day ?? 0)"
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
    }

    private func reminderBody(for habit: Habit) -> String {
        if habit.currentStreak >= 2 {
            return "Keep your \(habit.currentStreak)-day streak going 🔥"
        }
        switch habit.type {
        case .boolean:
            return "Time for \(habit.name.lowercased())."
        default:
            let unit = habit.unit.map { " \($0)" } ?? ""
            return "Today's goal: \(habit.targetValue)\(unit)."
        }
    }

    private func moodRequest(fireDate: Date, calendar: Calendar) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "How was your day?"
        content.body = "Take a moment to log your mood. A few words help your weekly report."
        content.sound = .default
        content.categoryIdentifier = Self.moodCategory
        content.threadIdentifier = "mood"

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let id = "\(Self.moodPrefix)\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
    }

    // MARK: - Weekly recap

    private func recapRequest(fireDate: Date, now: Date, habits: [Habit], context: ModelContext,
                              calendar: Calendar) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "Your week in review"
        content.sound = .default
        content.categoryIdentifier = Self.recapCategory
        content.threadIdentifier = "recap"

        // The text is fixed when scheduled, so only quote numbers when the recap is due soon
        if fireDate.timeIntervalSince(now) < 18 * 3600 {
            content.body = recapBody(weekOf: fireDate, habits: habits, context: context, calendar: calendar)
        } else {
            content.body = "See how your habits and mood went this week."
        }

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let id = "\(Self.recapPrefix)\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
    }

    /// e.g. "18 habits done · 4 good-mood days. Your best: Meditate (6 days). Tap to see your week."
    private func recapBody(weekOf date: Date, habits: [Habit], context: ModelContext, calendar: Calendar) -> String {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: date) else {
            return "See how your habits and mood went this week."
        }

        var doneCount = 0
        var best: (name: String, days: Int)?
        for habit in habits {
            let days = (habit.completions ?? []).filter { $0.status == .completed && week.contains($0.date) }.count
            doneCount += days
            if days > (best?.days ?? 0) { best = (habit.name, days) }
        }

        let start = week.start, end = week.end
        let moods = (try? context.fetch(FetchDescriptor<Mood>(predicate: #Predicate { $0.moodDate >= start && $0.moodDate < end }))) ?? []
        let goodDays = Set(moods.filter { $0.moodType.score >= 4 }.map { calendar.startOfDay(for: $0.moodDate) }).count

        var parts = ["\(doneCount) habit\(doneCount == 1 ? "" : "s") done"]
        if !moods.isEmpty { parts.append("\(goodDays) good-mood day\(goodDays == 1 ? "" : "s")") }
        var body = parts.joined(separator: " · ") + "."
        if let best, best.days >= 2 { body += " Your best: \(best.name) (\(best.days) days)." }
        return body + " Tap to see your week."
    }

    // MARK: - Responses

    fileprivate func handle(response: UNNotificationResponse) async {
        let content = response.notification.request.content
        switch content.categoryIdentifier {
        case Self.moodCategory:
            AppRouter.shared.openMoodEntry()

        case Self.recapCategory:
            AppRouter.shared.selectedTab = AppRouter.Tab.reports

        case Self.habitCategory, Self.habitQuickCategory:
            if response.actionIdentifier == Self.doneAction,
               let id = content.userInfo[Self.habitIDKey] as? String,
               let container = modelContainer {
                let context = ModelContext(container)
                if let habit = HabitActions.habit(withID: id, in: context) {
                    HabitActions.markDone(habit)
                    try? context.save()
                    WidgetCenter.shared.reloadAllTimelines()
                }
            } else {
                AppRouter.shared.selectedTab = AppRouter.Tab.home
            }

        default:
            break
        }
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    /// Show reminders as banners even while the app is open.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            didReceive response: UNNotificationResponse) async {
        await handle(response: response)
    }
}
