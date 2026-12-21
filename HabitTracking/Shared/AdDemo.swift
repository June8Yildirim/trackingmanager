//
//  AdDemo.swift
//  HabitTracking
//
//  Debug builds only. `-adDemo celebrate | focus | bands` opens the app on a throwaway
//  in-memory store with clean sample habits and plays one scene by itself, for recording
//  social media ads (see docs/marketing/AD_SCRIPTS.md). Real data is never shown or changed.
//

#if DEBUG
import SwiftUI
import SwiftData

@MainActor
enum AdDemo {
    enum Scene: String { case celebrate, focus, bands }

    nonisolated static var scene: Scene? {
        UserDefaults.standard.string(forKey: "adDemo").flatMap(Scene.init(rawValue:))
    }
    nonisolated static var isActive: Bool { scene != nil }

    // MARK: Store

    /// A fresh in-memory store with the demo habits and a few weeks of history.
    static func makeContainer() -> ModelContainer {
        prepareDefaults()
        let container = try! ModelContainer(for: SharedStore.schema,
                                            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        seed(container.mainContext)
        return container
    }

    private static func prepareDefaults() {
        let d = UserDefaults.standard
        d.set(true, forKey: OnboardingView.completedKey)
        d.set(true, forKey: "hasLoadedSampleData_v4")
        d.set(true, forKey: "checkIns.reconciled.v1")
        d.set(true, forKey: "celebrations.enabled")
        d.set(AppAppearance.light.rawValue, forKey: AppAppearance.storageKey)
        d.set(true, forKey: "focus.cyclesEnabled")
        d.set(true, forKey: "focus.autoStartBreaks")
        d.set(false, forKey: "focus.autoStartFocus")
        d.set(false, forKey: "focus.askForNotes")
        d.set(5, forKey: "focus.shortBreakMinutes")
        d.removeObject(forKey: "focusSession.v2")
        d.set(Date(), forKey: "appVersionChecker.lastCheck")
    }

    private struct Spec {
        let name: String, icon: String, ink: Ink, type: HabitType, target: Int, unit: String?
        let band: HabitTimeOfDay, hour: Int, minute: Int, tags: [String]
    }

    private static let specs: [Spec] = [
        Spec(name: "Meditate", icon: "brain.head.profile", ink: .violet, type: .duration, target: 10, unit: "min",
             band: .morning, hour: 7, minute: 0, tags: ["Mind"]),
        Spec(name: "Morning walk", icon: "figure.walk", ink: .fern, type: .boolean, target: 1, unit: nil,
             band: .morning, hour: 7, minute: 30, tags: ["Health"]),
        Spec(name: "Drink water", icon: "drop.fill", ink: .sky, type: .numeric, target: 8, unit: "glasses",
             band: .afternoon, hour: 12, minute: 0, tags: ["Health"]),
        Spec(name: "Stretch", icon: "figure.cooldown", ink: .tangerine, type: .boolean, target: 1, unit: nil,
             band: .afternoon, hour: 15, minute: 0, tags: ["Health"]),
        Spec(name: "Read", icon: "book.fill", ink: .berry, type: .duration, target: 20, unit: "min",
             band: .evening, hour: 21, minute: 0, tags: ["Mind"]),
        Spec(name: "Journal", icon: "pencil.line", ink: .marigold, type: .boolean, target: 1, unit: nil,
             band: .evening, hour: 22, minute: 0, tags: ["Mind"]),
    ]

    private static func seed(_ context: ModelContext) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        for (index, spec) in specs.enumerated() {
            let habit = Habit(name: spec.name, category: .health, type: spec.type, targetValue: spec.target,
                              unit: spec.unit, colorHex: spec.ink.hex, icon: spec.icon,
                              startDate: calendar.date(byAdding: .day, value: -45, to: today) ?? today)
            habit.status = .active
            habit.timeOfDay = spec.band
            habit.isReminderEnabled = true
            habit.reminderTime = calendar.date(bySettingHour: spec.hour, minute: spec.minute, second: 0, of: today)
            habit.tags = spec.tags
            habit.sortOrder = index + 1
            context.insert(habit)
            // History: most days done, a few misses, recent run unbroken (nice streaks)
            for offset in 1...40 {
                guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
                let missed = offset > 9 && (offset * (index + 3)) % 7 == 0
                if !missed {
                    HabitActions.setValue(habit, to: HabitActions.fullValue(for: habit),
                                          on: day.addingTimeInterval(12 * 3600))
                }
            }
            // The bands scene starts with the morning already under way
            if scene == .bands, spec.band == .morning {
                HabitActions.markDone(habit, on: Date())
            }
        }
        // Moods for the Mood tab and reports
        let pool: [MoodType] = [.happy, .content, .productive, .relaxed, .excited, .grateful, .neutral, .tired]
        for offset in 0...30 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            context.insert(Mood(date: day, moodType: offset == 0 ? .happy : pool[(offset * 5) % pool.count], note: nil))
        }
        try? context.save()
    }

    // MARK: Director

    /// Plays the scene. Called once when the app appears.
    static func run() {
        guard let scene else { return }
        Task { @MainActor in
            // Time for the recorder to start once the app is on screen
            try? await Task.sleep(for: .seconds(5))
            switch scene {
            case .celebrate: await celebrate()
            case .focus: await focus()
            case .bands: await bands()
            }
        }
    }

    private static var context: ModelContext { ModelContainer.shared.mainContext }
    private static var router: AppRouter { AppRouter.shared }

    private static func habit(_ name: String) -> Habit? {
        try? context.fetch(FetchDescriptor<Habit>()).first { $0.name == name }
    }

    private static func wait(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds))
    }

    private static func act(_ change: () -> Void) {
        withAnimation(.snappy) { change() }
        try? context.save()
    }

    private static func tab(_ index: Int) async {
        router.selectedTab = index
        await wait(1.3)
    }

    /// Ad 1: check everything off, fireworks, then a tour of the tabs.
    private static func celebrate() async {
        await tab(AppRouter.Tab.habits)
        for name in ["Meditate", "Morning walk"] {
            if let h = habit(name) { act { HabitActions.markDone(h, on: Date()) } }
            await wait(0.9)
        }
        if let water = habit("Drink water") {
            for _ in 0..<8 {
                act { HabitActions.increment(water, on: Date()) }
                await wait(0.3)
            }
        }
        await wait(0.6)
        for name in ["Stretch", "Read", "Journal"] {
            if let h = habit(name) { act { HabitActions.markDone(h, on: Date()) } }
            await wait(1.0)
        }
        await wait(3.5)
        for index in [AppRouter.Tab.home, AppRouter.Tab.reports, AppRouter.Tab.mood, AppRouter.Tab.habits] {
            await tab(index)
        }
    }

    /// Ad 2: set 25 minutes, start, the mini timer follows, then the break screen.
    private static func focus() async {
        let session = FocusSession.shared
        session.focusHabitID = habit("Read")?.id
        session.setDuration(25 * 60)
        await tab(AppRouter.Tab.focus)
        await wait(1.5)
        session.start()
        await wait(4)
        await tab(AppRouter.Tab.home)
        await wait(1.5)
        await tab(AppRouter.Tab.habits)
        await wait(1)
        // Jump to the break: a 2-second round that ends on its own
        session.reset()
        session.setDuration(2)
        session.start()
        await wait(2.4)
        _ = session.completeIfDue()
        await tab(AppRouter.Tab.focus)
        await wait(9)
    }

    /// Ad 3: the day bands fill up, the theme turns to night, then reports.
    private static func bands() async {
        await tab(AppRouter.Tab.habits)
        await wait(0.5)
        if let water = habit("Drink water") {
            for _ in 0..<8 {
                act { HabitActions.increment(water, on: Date()) }
                await wait(0.25)
            }
        }
        if let h = habit("Stretch") { act { HabitActions.markDone(h, on: Date()) } }
        await wait(2)
        UserDefaults.standard.set(AppAppearance.dark.rawValue, forKey: AppAppearance.storageKey)
        await wait(3)
        await tab(AppRouter.Tab.reports)
        await wait(2.5)
        await tab(AppRouter.Tab.home)
        await wait(2)
    }
}
#endif
