//
//  HabitTrackingApp.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData
import BackgroundTasks
import WidgetKit
import AppIntents


@main
struct HabitTrackingApp: App {
    @Environment(\.scenePhase) private var scenePhase
    let container: ModelContainer
    @AppStorage(OnboardingView.completedKey) private var hasCompletedOnboarding = false
    @AppStorage(AppAppearance.storageKey) private var appearance = AppAppearance.system
    
    private static let backgroundTaskIdentifier = "ca.yildirim.HabitTracking.refresh"
    /// Set when the store opened in a fallback mode at launch (see `StoreHealth`).
    @State private var storeIssue = StoreHealth.issue
    private let versionChecker = AppVersionChecker.shared
    
    init() {
        container = ModelContainer.shared
        // Xcode previews run this init too; background tasks and notifications aren't available there.
        guard !SharedStore.isRunningForPreviews else { return }
        setupBackgroundFetch()
        NotificationManager.shared.setup(modelContainer: container)
        // Lock Screen / Control Center focus buttons run in the app, even when it's launched for them
        FocusSession.shared.installControlHandler()
       
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if versionChecker.isUpdateAvailable && !SharedStore.isRunningForPreviews {
                    // Swapped in for the app, not laid over it, so open sheets and onboarding go away too
                    UpdateRequiredView()
                        .preferredColorScheme(appearance.colorScheme)
                } else {
                    MainTabView()
                        .environment(\.calendar, .app) // date pickers start on Monday too
                        .preferredColorScheme(appearance.colorScheme)
                        .fullScreenCover(isPresented: .init(get: { !hasCompletedOnboarding && !SharedStore.isRunningForPreviews },
                                                            set: { if !$0 { hasCompletedOnboarding = true } })) {
                            OnboardingView(onFinish: { hasCompletedOnboarding = true })
                                .preferredColorScheme(appearance.colorScheme)
                        }
                }
            }
                .onAppear {
                    BackgroundFetchService.shared.setup(modelContainer: container)
//                    #if DEBUG || targetEnvironment(simulator) || DEVELOPMENT
                        let context = ModelContext(container)
                        // Anyone who already has habits (an update, or a restored device) skips onboarding.
                        // Brand-new users get onboarding instead of the sample habits.
                        #if DEBUG
                        // Debug builds: `-showOnboarding YES` shows the tour even when habits exist
                        let forceOnboarding = UserDefaults.standard.bool(forKey: "showOnboarding")
                        if forceOnboarding { hasCompletedOnboarding = false }
                        #else
                        let forceOnboarding = false
                        #endif
                        if !hasCompletedOnboarding && !forceOnboarding {
                            let habitCount = (try? context.fetchCount(FetchDescriptor<Habit>())) ?? 0
                            if habitCount > 0 {
                                hasCompletedOnboarding = true
                            } else {
                                DataSeeder.shared.skipSampleData()
                            }
                        }
                        // One time: recompute counters that older versions let drift (audit H-02)
                        if !UserDefaults.standard.bool(forKey: "checkIns.reconciled.v1") {
                            for habit in (try? context.fetch(FetchDescriptor<Habit>())) ?? [] {
                                HabitActions.reconcile(habit)
                            }
                            try? context.save()
                            UserDefaults.standard.set(true, forKey: "checkIns.reconciled.v1")
                        }
                        // One time: habits that share a colour get their own
                        HabitColors.separateOnce(in: context)
                        #if DEBUG
                        if UserDefaults.standard.bool(forKey: "debugCheckInSelfTest") {
                            CheckInSelfTest.run()
                        }
                        AdDemo.run()
                        // Sample habits only in debug builds: never fabricated history for real users (audit M-01)
                        DataSeeder.shared.loadSampleDataIfNeeded(context: context)
                        #endif
                    #if DEBUG
                    // Debug builds: `-openLink habittracking://reports` opens a widget link at launch
                    if let link = UserDefaults.standard.string(forKey: "openLink").flatMap(URL.init(string:)) {
                        AppRouter.shared.handle(url: link)
                    }
                    // Debug builds: `-debugSeedMoods 60` fills the last N days with sample moods (for report checks)
                    let seedDays = UserDefaults.standard.integer(forKey: "debugSeedMoods")
                    if seedDays > 0 {
                        let calendar = Calendar.current
                        let existing = Set(((try? context.fetch(FetchDescriptor<Mood>())) ?? []).map { calendar.startOfDay(for: $0.moodDate) })
                        let pool: [MoodType] = [.happy, .content, .excited, .neutral, .tired, .sad, .productive, .relaxed, .stressed, .grateful]
                        let tagPool: [MoodTag] = [.sleep, .work, .exercise, .family, .friends, .rest]
                        for offset in 1...seedDays {
                            guard let day = calendar.date(byAdding: .day, value: -offset, to: calendar.startOfDay(for: Date())),
                                  !existing.contains(day), offset % 5 != 0 else { continue }
                            let mood = Mood(date: day, moodType: pool[(offset * 7) % pool.count],
                                            note: ["Long walk, slept well", "Busy day at work", "Quiet evening reading", "Tired after training"][offset % 4])
                            mood.tags = [tagPool[offset % tagPool.count]]
                            context.insert(mood)
                        }
                        try? context.save()
                    }
                    // Debug builds: `-debugLogMood happy` logs today's mood at launch (for trying mood colors)
                    if let raw = UserDefaults.standard.string(forKey: "debugLogMood"),
                       let moodType = MoodType(rawValue: raw) {
                        let start = Calendar.current.startOfDay(for: Date())
                        let existing = (try? context.fetch(FetchDescriptor<Mood>()))?
                            .first { Calendar.current.isDate($0.moodDate, inSameDayAs: start) }
                        let note = UserDefaults.standard.string(forKey: "debugMoodNote")
                        let mood = existing ?? Mood(date: start, moodType: moodType, note: nil)
                        if existing == nil { context.insert(mood) }
                        mood.moodType = moodType
                        if let note { mood.note = note; mood.tags = [.work, .sleep] }
                        mood.updatedAt = Date()
                        try? context.save()
                    }
                    #endif
//                    #endif
                }
                .onOpenURL { url in
                    AppRouter.shared.handle(url: url)
                }
                .alert(storeIssue?.title ?? "", isPresented: .init(get: { storeIssue != nil },
                                                                   set: { if !$0 { storeIssue = nil } })) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(storeIssue?.message ?? "")
                }
                .onChange(of: scenePhase) { oldPhase, newPhase in
                    if newPhase == .background {
                        Self.scheduleBackgroundFetch()
                        // Push today's changes out to widgets and skip reminders for habits already done
                        WidgetCenter.shared.reloadAllTimelines()
                        // Let Siri learn new or renamed habits ("Log <habit> in Habitizer")
                        HabitShortcuts.updateAppShortcutParameters()
                        Task { await NotificationManager.shared.refreshAll() }
                    } else if newPhase == .active {
                        // Log a focus session that finished while the app was away
                        FocusSession.shared.completeIfDue()
                        Task {
                            // Reset broken streaks (or keep frozen ones) as soon as the app opens
                            await BackgroundFetchService.shared.performBackgroundFetch()
                            await NotificationManager.shared.refreshAll()
                            // Check for updates when app becomes active
                            await AppVersionChecker.shared.checkForUpdates()
                        }
                    }
                }
        }
        .modelContainer(container)
    }
    
    private func setupBackgroundFetch() {
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.backgroundTaskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            Self.handleBackgroundFetch(task: refreshTask)
        }
        print("✅ Background fetch handler registered")
    }
    
    private static func scheduleBackgroundFetch() {
        let request = BGAppRefreshTaskRequest(identifier: backgroundTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes minimum
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("✅ Background fetch scheduled")
        } catch {
            print("❌ Could not schedule background fetch: \(error)")
        }
    }
    
    private static func handleBackgroundFetch(task: BGAppRefreshTask) {
        scheduleBackgroundFetch() // Schedule next fetch
        
        let work = Task { @MainActor in
            await BackgroundFetchService.shared.performBackgroundFetch()
            // Keep the next days of reminders topped up even if the app isn't opened
            await NotificationManager.shared.refreshAll()
            WidgetCenter.shared.reloadAllTimelines()
            // Report exactly once: the expiration handler reports when cancelled
            if !Task.isCancelled {
                task.setTaskCompleted(success: true)
            }
        }

        task.expirationHandler = {
            print("⏰ Background task expired")
            work.cancel()
            task.setTaskCompleted(success: false)
        }
    }
}

#Preview("Main Tab View") {
    let container = ModelContainer.habitTrackerContainer
    let context = ModelContext(container)
    DataSeeder.shared.loadSampleDataIfNeeded(context: context)
    
    return MainTabView()
        .modelContainer(container)
}
