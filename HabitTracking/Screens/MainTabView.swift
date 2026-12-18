//
//  MainTabView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

 

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Bindable private var router = AppRouter.shared
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var navigationPath = NavigationPath()
    @State private var isMenuOpen = false
    @State private var versionChecker = AppVersionChecker.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Recent moods, to find today's; the app's tint takes on the color of the day's mood.
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]

    private var todaysMood: MoodType? {
        moods.first { Calendar.current.isDateInToday($0.moodDate) }?.moodType
    }
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }

    private let focusSession = FocusSession.shared

    static let tabItems: [LiquidTabItem] = [
        .init(tag: AppRouter.Tab.home, title: "Home", icon: "house", selectedIcon: "house.fill"),
        .init(tag: AppRouter.Tab.habits, title: "Habits", icon: "square.stack", selectedIcon: "square.stack.fill"),
        .init(tag: AppRouter.Tab.focus, title: "Focus", icon: "timer", selectedIcon: "timer"),
        .init(tag: AppRouter.Tab.mood, title: "Mood", icon: "face.smiling", selectedIcon: "face.smiling.inverse"),
        .init(tag: AppRouter.Tab.reports, title: "Reports", icon: "chart.bar", selectedIcon: "chart.bar.fill"),
    ]

    /// The mini timer shows on every tab but Focus while a session is running or paused.
    private var showsFocusAccessory: Bool {
        // A running session whose time is up is about to finish; don't show a 0:00 timer
        focusSession.isMidSession && router.selectedTab != AppRouter.Tab.focus
            && (focusSession.isPaused || (focusSession.endDate ?? .distantPast) > Date())
    }
    
    var body: some View {
        ZStack {
            // Liquid Glass tab bar: shrinks while scrolling, with a mini Focus timer above it
            // while a session runs (iOS 26; plain tab bar before that)
            TabView(selection: $router.selectedTab) {
                // The system tab bar is hidden: LiquidTabBar below replaces it
                Tab("Home", systemImage: "house", value: AppRouter.Tab.home) {
                    DailyHabitsScreen()
                        .toolbar(.hidden, for: .tabBar)
                        .tabBarSpace(showsFocusTimer: showsFocusAccessory)
                }
                Tab("Habits", systemImage: "square.stack", value: AppRouter.Tab.habits) {
                    AllHabitScreen()
                        .toolbar(.hidden, for: .tabBar)
                        .tabBarSpace(showsFocusTimer: showsFocusAccessory)
                }
                Tab("Focus", systemImage: "timer", value: AppRouter.Tab.focus) {
                    FocusScreen()
                        .toolbar(.hidden, for: .tabBar)
                        .tabBarSpace(showsFocusTimer: showsFocusAccessory)
                }
                Tab("Mood", systemImage: "face.smiling", value: AppRouter.Tab.mood) {
                    MoodScreen()
                        .toolbar(.hidden, for: .tabBar)
                        .tabBarSpace(showsFocusTimer: showsFocusAccessory)
                }
                Tab("Reports", systemImage: "chart.bar", value: AppRouter.Tab.reports) {
                    ReportScreen()
                        .toolbar(.hidden, for: .tabBar)
                        .tabBarSpace(showsFocusTimer: showsFocusAccessory)
                }
            }
            // Floats over the screens; each screen reserves room for it with `tabBarSpace`
            .overlay(alignment: .bottom) {
                ZStack(alignment: .bottom) {
                    // Not on the Focus tab during a break: that screen turns dark
                    if !(router.selectedTab == AppRouter.Tab.focus && focusSession.phase.isBreak) {
                        TabBarBackdrop(showsFocusTimer: showsFocusAccessory)
                    }
                    LiquidTabBar(selection: $router.selectedTab, items: Self.tabItems,
                                 showsFocusTimer: showsFocusAccessory,
                                 accent: todaysMood?.color ?? Color.accent)
                        .frame(maxWidth: .infinity)
                }
            }
            // The bar stays put when a keyboard opens
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .background(Color.backgroundTransparent(for: colorScheme))
            // Before a mood is logged the app uses its orange; after, the color of today's mood
            .tint(todaysMood?.color ?? Color.accent)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.4), value: todaysMood)
            // Share today's weather so the paper on every screen can lean toward it
            .onAppear { MoodAtmosphere.shared.weather = todaysMood?.weather }
            .onChange(of: todaysMood) { _, mood in
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.6)) {
                    MoodAtmosphere.shared.weather = mood?.weather
                }
            }
            .zIndex(0)
            // Confetti and a congratulations toast when a habit is finished
            .overlay { CelebrationOverlay() }
            .safeAreaInset(edge: .top, spacing: 0) {
                ZStack {
                    if versionChecker.isUpdateAvailable {
                        ForceUpdateBanner()
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: versionChecker.isUpdateAvailable)
            }
            .task {
                await AppVersionChecker.shared.checkForUpdates()
            }
//
        }
        .edgesIgnoringSafeArea(.all)
    }
}

 
#Preview {
    MainTabView()
        .modelContainer(ModelContainer.previewContainer())
}
