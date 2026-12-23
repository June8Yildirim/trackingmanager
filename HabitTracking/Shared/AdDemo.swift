//
//  AdDemo.swift
//  HabitTracking
//
//  Debug builds only. `-adDemo celebrate | focus | bands | weather | forgive | autolog` opens the app on a throwaway
//  in-memory store with clean sample habits and plays one scene by itself, for recording
//  social media ads (see docs/marketing/AD_SCRIPTS.md). Real data is never shown or changed.
//

import SwiftUI
import SwiftData

#if DEBUG

@MainActor
enum AdDemo {
    enum Scene: String { case celebrate, focus, bands, weather, forgive, autolog }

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
        d.set(!d.bool(forKey: "debugSameColors"), forKey: "habitColors.distinct.v1")
        d.set(true, forKey: "celebrations.enabled")
        d.set(AppAppearance.light.rawValue, forKey: AppAppearance.storageKey)
        // The autolog scene stays on the timer, where the "Added 20 min to Read" message shows
        d.set(scene != .autolog, forKey: "focus.cyclesEnabled")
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
            // `-debugSameColors YES`: all blue, to try giving each habit its own colour
            if UserDefaults.standard.bool(forKey: "debugSameColors") { habit.colorHex = "#007AFF" }
            context.insert(habit)
            // History: most days done, a few misses, recent run unbroken (nice streaks)
            for offset in 1...40 {
                guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
                var missed = offset > 9 && (offset * (index + 3)) % 7 == 0
                if scene == .weather {
                    // Some habits come easier than others, so "easiest first" has something to sort
                    let everyNth = ["Drink water": 3, "Meditate": 4, "Journal": 6, "Read": 5][spec.name]
                    missed = everyNth.map { offset % $0 == 0 } ?? false
                }
                if scene == .forgive, spec.name == "Morning walk" {
                    // One missed day lately, forgiven by the weekly streak freeze
                    missed = offset == 4
                }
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
        // The weather scene starts before today's mood is logged
        for offset in (scene == .weather ? 1 : 0)...30 {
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
            case .weather: await weather()
            case .forgive: await forgive()
            case .autolog: await autolog()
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

    /// Prints when a beat happens, to line captions up with the recording.
    private static func mark(_ name: String) {
        print("ADMARK \(name) \(Date().timeIntervalSince1970)")
        fflush(stdout)
    }

    /// Ad 4: today's mood changes the weather, and a hard day puts the easiest habits first.
    private static func weather() async {
        router.selectedTab = AppRouter.Tab.home
        mark("start")
        await wait(2.5)
        let mood = Mood(date: Calendar.current.startOfDay(for: Date()), moodType: .ecstatic, note: nil)
        for type in [MoodType.ecstatic, .happy, .neutral, .tired, .sad] {
            mark(type.rawValue)
            withAnimation(.easeInOut(duration: 0.6)) {
                if type == .ecstatic { context.insert(mood) }
                mood.moodType = type
            }
            try? context.save()
            await wait(type == .sad ? 6 : 2.2)
        }
        mark("tabs")
        await tab(AppRouter.Tab.mood)
        mark("end")
        await wait(2)
    }

    /// Ad 5: a missed day and then a week off, with the streak still standing.
    private static func forgive() async {
        router.selectedTab = AppRouter.Tab.habits
        guard let walk = habit("Morning walk") else { return }
        let stage = AdDemoStage.shared
        mark("start")
        await wait(1)
        stage.detail = walk
        mark("detail")
        await wait(3)
        scrollFrontmost(to: 560)
        mark("calendar")
        await wait(3.5)
        stage.detail = nil
        await wait(1)
        stage.skipDays = walk
        mark("skipsheet")
        await wait(3.5)
        // What the sheet's "Skip 7 Days" button does
        let today = Calendar.current.startOfDay(for: Date())
        act { HabitActions.skipRange(walk, from: today, through: Calendar.current.date(byAdding: .day, value: 6, to: today) ?? today) }
        stage.skipDays = nil
        mark("skipped")
        await wait(3)
        stage.detail = walk
        mark("detail2")
        await wait(4)
        mark("end")
    }

    /// Ad 6: a focus session on "Read" (sped up) checks the habit off by itself.
    private static func autolog() async {
        let session = FocusSession.shared
        session.reset()
        session.focusHabitID = habit("Read")?.id
        session.setDuration(20 * 60)
        router.selectedTab = AppRouter.Tab.habits
        mark("start")
        await wait(3)
        mark("focus")
        await tab(AppRouter.Tab.focus)
        await wait(1)
        session.start()
        mark("play")
        await wait(2)
        mark("timelapse")
        while session.remaining() > 4 {
            session.debugFastForward(by: 12)
            await wait(1.0 / 30.0)
        }
        await wait(Double(session.remaining()))
        while !session.completeIfDue(), session.isRunning { await wait(0.05) }
        mark("done")
        await wait(4)
        await tab(AppRouter.Tab.habits)
        mark("habits")
        await wait(4)
        mark("end")
    }

    /// Scrolls whatever is on top, so a scene can show content below the fold.
    private static func scrollFrontmost(to y: CGFloat) {
        let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
        var top = window?.rootViewController
        while let next = top?.presentedViewController { top = next }
        var queue = [top?.view].compactMap { $0 }
        while !queue.isEmpty {
            let view = queue.removeFirst()
            if let scroll = view as? UIScrollView, scroll.contentSize.height > scroll.bounds.height + 100 {
                UIView.animate(withDuration: 1.1, delay: 0, options: .curveEaseInOut) {
                    scroll.contentOffset.y = min(y, scroll.contentSize.height - scroll.bounds.height)
                }
                return
            }
            queue.append(contentsOf: view.subviews)
        }
    }
}

/// Screens a scene opens on top of the Habits tab.
@MainActor
@Observable
final class AdDemoStage {
    static let shared = AdDemoStage()
    var detail: Habit?
    var skipDays: Habit?
}

private struct AdDemoStageModifier: ViewModifier {
    @Bindable private var stage = AdDemoStage.shared

    func body(content: Content) -> some View {
        content
            .sheet(item: $stage.detail) { habit in NavigationStack { HabitDetailScreen(habit: habit) } }
            .background { Color.clear.sheet(item: $stage.skipDays) { SkipDaysSheet(habit: $0) } }
    }
}
#endif

extension View {
    /// Lets ad scenes open sheets. Does nothing outside debug ad recordings.
    @ViewBuilder
    func adDemoStage() -> some View {
        #if DEBUG
        if AdDemo.isActive { modifier(AdDemoStageModifier()) } else { self }
        #else
        self
        #endif
    }
}
