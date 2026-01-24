//
//  ReportView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData
import Charts

struct ReportScreen: View {
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @State private var selectedPeriod: TimePeriod = .week
    @State private var selectedHabit: Habit?
    
    // Cached computed values to avoid recalculating on every render
    @State private var cachedCompletionStats: (completed: Int, total: Int) = (0, 0)
    @State private var cacheKey: String = ""
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    enum TimePeriod: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }
    
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    private var completionStats: (completed: Int, total: Int) {
        let newCacheKey = "\(selectedPeriod.rawValue)-\(habits.count)-\(Date().timeIntervalSince1970 / 3600)" // Cache for 1 hour
        if newCacheKey != cacheKey {
            updateCachedStats()
        }
        return cachedCompletionStats
    }
    
    private func updateCachedStats() {
        let period = ReportViewUtils.getPeriodDates(for: selectedPeriod)
        let relevantHabits = activeHabits.filter { habit in
            habit.startDate <= period.end &&
            (habit.endDate == nil || habit.endDate! >= period.start)
        }
        
        var completed = 0
        var total = 0
        
        for habit in relevantHabits {
            let expectedCompletions = habit.getExpectedCompletions(for: period)
            let actualCompletions = (habit.completions ?? []).filter { completion in
                period.contains(completion.date) && completion.status == .completed
            }.count
            
            total += expectedCompletions
            completed += actualCompletions
        }
        
        cachedCompletionStats = (completed, total)
        cacheKey = "\(selectedPeriod.rawValue)-\(habits.count)"
    }
    
    var body: some View {
        NavigationStack {
            if isIPad {
                iPadLayout
            } else {
                iPhoneLayout
            }
        }
    }
    
    private var iPhoneLayout: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Period selector
                Picker("Period", selection: $selectedPeriod) {
                    ForEach(TimePeriod.allCases, id: \.self) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)
                .onChange(of: selectedPeriod) {
                    updateCachedStats()
                }
                .onAppear {
                    updateCachedStats()
                }
                if selectedPeriod == .week  {
                    // Repository-style grid layout
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                            // Completion Rate Card
                            StatCard(
                                title: "Completion",
                                icon: "checkmark.circle.fill",
                                iconColor: .green,
                                value: {
                                    let stats = completionStats
                                    let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                                    return "\(Int(rate * 100))%"
                                }(),
                                subtitle: {
                                    let stats = completionStats
                                    return "\(stats.completed)/\(stats.total)"
                                }(),
                                colorScheme: colorScheme
                            )
                            
                            // Average Mood Card
                            MoodStatCard(
                                period: ReportViewUtils.getPeriodDates(for: selectedPeriod),
                                colorScheme: colorScheme
                            )
                            
                            // Total Habits Card
                            StatCard(
                                title: "Active Habits",
                                icon: "list.bullet",
                                iconColor: .blue,
                                value: "\(activeHabits.count)",
                                subtitle: "Currently tracking",
                                colorScheme: colorScheme
                            )
                            
                            // Total Streaks Card
                            let totalStreaks = activeHabits.reduce(0) { $0 + $1.currentStreak }
                            StatCard(
                                title: "Total Streaks",
                                icon: "flame.fill",
                                iconColor: .orange,
                                value: "\(totalStreaks)",
                                subtitle: "Combined days",
                                colorScheme: colorScheme
                            )
                            
                            // Longest Streak Card
                            if let longestStreak = activeHabits.map({ $0.longestStreak }).max(), longestStreak > 0 {
                                StatCard(
                                    title: "Best Streak",
                                    icon: "star.fill",
                                    iconColor: .yellow,
                                    value: "\(longestStreak)",
                                    subtitle: "Days in a row",
                                    colorScheme: colorScheme
                                )
                            }
                            
                            // Completion Rate Card
                            let stats = completionStats
                            let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                            StatCard(
                                title: "Success Rate",
                                icon: "chart.bar.fill",
                                iconColor: rate >= 0.8 ? .green : rate >= 0.5 ? .orange : .red,
                                value: "\(Int(rate * 100))%",
                                subtitle: "This period",
                                colorScheme: colorScheme
                            )
                        }
                        .padding(.horizontal)
                    }
                    // Period-specific views
                    Group {
                        switch selectedPeriod {
                        case .week:
                            WeekCalendarView(habits: activeHabits, colorScheme: colorScheme)
                        case .year:
                            HeatmapCalendarView(habits: activeHabits, period: selectedPeriod)
                        case .month:
                            MonthCalendarView(habits: activeHabits, colorScheme: colorScheme)
                        }
                    }
                    
                    // Charts Section - Repository Style
                    VStack(spacing: 16) {
                        // Habit Completion Chart Card
                        if !activeHabits.isEmpty {
                            RepositoryChartCard(
                                title: "Completion Trends",
                                icon: "chart.line.uptrend.xyaxis",
                                colorScheme: colorScheme
                            ) {
                                HabitCompletionChart(habits: activeHabits, period: selectedPeriod)
                                    .frame(height: 200)
                            }
                        }
                        
                        // Mood Trend Chart Card
                        RepositoryChartCard(
                            title: "Mood Trends",
                            icon: "heart.circle.fill",
                            colorScheme: colorScheme
                        ) {
                            MoodTrendChart(period: selectedPeriod)
                                .frame(height: 200)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Reports")
            .background(Color.backgroundPrimary(for: colorScheme))
    }
    
    private var iPadLayout: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // Left sidebar - Period selector and quick stats
                VStack(alignment: .leading, spacing: 20) {
                    Text("Reports")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    // Period selector
                    Picker("Period", selection: $selectedPeriod) {
                        ForEach(TimePeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: selectedPeriod) {
                        updateCachedStats()
                    }
                    .onAppear {
                        updateCachedStats()
                    }
                    
                    Divider()
                    
                    // Quick stats summary
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Summary")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        let stats = completionStats
                        let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Completion Rate")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(Int(rate * 100))%")
                                    .font(.headline)
                                    .foregroundColor(.accent)
                            }
                            
                            HStack {
                                Text("Completed")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(stats.completed)/\(stats.total)")
                                    .font(.headline)
                                    .foregroundColor(.green)
                            }
                            
                            HStack {
                                Text("Active Habits")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(activeHabits.count)")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                            }
                            
                            let totalStreaks = activeHabits.reduce(0) { $0 + $1.currentStreak }
                            HStack {
                                Text("Total Streaks")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(totalStreaks)")
                                    .font(.headline)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    .padding()
                    .background(Color.cardBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .frame(width: min(300, geometry.size.width * 0.25))
                .background(Color.backgroundSecondary(for: colorScheme))
                
                // Main content - Charts and visualizations
                ScrollView {
                    VStack(spacing: 20) {
                        if selectedPeriod == .week {
                            // iPad-optimized grid with 3 columns
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16),
                                GridItem(.flexible(), spacing: 16)
                            ], spacing: 16) {
                                // Completion Rate Card
                                StatCard(
                                    title: "Completion",
                                    icon: "checkmark.circle.fill",
                                    iconColor: .green,
                                    value: {
                                        let stats = completionStats
                                        let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                                        return "\(Int(rate * 100))%"
                                    }(),
                                    subtitle: {
                                        let stats = completionStats
                                        return "\(stats.completed)/\(stats.total)"
                                    }(),
                                    colorScheme: colorScheme
                                )
                                
                                // Average Mood Card
                                MoodStatCard(
                                    period: ReportViewUtils.getPeriodDates(for: selectedPeriod),
                                    colorScheme: colorScheme
                                )
                                
                                // Total Habits Card
                                StatCard(
                                    title: "Active Habits",
                                    icon: "list.bullet",
                                    iconColor: .blue,
                                    value: "\(activeHabits.count)",
                                    subtitle: "Currently tracking",
                                    colorScheme: colorScheme
                                )
                                
                                // Total Streaks Card
                                let totalStreaks = activeHabits.reduce(0) { $0 + $1.currentStreak }
                                StatCard(
                                    title: "Total Streaks",
                                    icon: "flame.fill",
                                    iconColor: .orange,
                                    value: "\(totalStreaks)",
                                    subtitle: "Combined days",
                                    colorScheme: colorScheme
                                )
                                
                                // Longest Streak Card
                                if let longestStreak = activeHabits.map({ $0.longestStreak }).max(), longestStreak > 0 {
                                    StatCard(
                                        title: "Best Streak",
                                        icon: "star.fill",
                                        iconColor: .yellow,
                                        value: "\(longestStreak)",
                                        subtitle: "Days in a row",
                                        colorScheme: colorScheme
                                    )
                                }
                                
                                // Success Rate Card
                                let stats = completionStats
                                let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                                StatCard(
                                    title: "Success Rate",
                                    icon: "chart.bar.fill",
                                    iconColor: rate >= 0.8 ? .green : rate >= 0.5 ? .orange : .red,
                                    value: "\(Int(rate * 100))%",
                                    subtitle: "This period",
                                    colorScheme: colorScheme
                                )
                            }
                            .padding(.horizontal)
                        }
                        
                        // Period-specific views
                        Group {
                            switch selectedPeriod {
                            case .week:
                                WeekCalendarView(habits: activeHabits, colorScheme: colorScheme)
                            case .year:
                                HeatmapCalendarView(habits: activeHabits, period: selectedPeriod)
                            case .month:
                                MonthCalendarView(habits: activeHabits, colorScheme: colorScheme)
                            }
                        }
                        
                        // Charts Section - Side by side on iPad
                        HStack(alignment: .top, spacing: 16) {
                            // Habit Completion Chart Card
                            if !activeHabits.isEmpty {
                                RepositoryChartCard(
                                    title: "Completion Trends",
                                    icon: "chart.line.uptrend.xyaxis",
                                    colorScheme: colorScheme
                                ) {
                                    HabitCompletionChart(habits: activeHabits, period: selectedPeriod)
                                        .frame(height: 250)
                                }
                            }
                            
                            // Mood Trend Chart Card
                            RepositoryChartCard(
                                title: "Mood Trends",
                                icon: "heart.circle.fill",
                                colorScheme: colorScheme
                            ) {
                                MoodTrendChart(period: selectedPeriod)
                                    .frame(height: 250)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                }
                .background(Color.backgroundPrimary(for: colorScheme))
                .navigationTitle("Reports")
            }
        }
    }
    
    private func getPeriodDates(for period: TimePeriod) -> DateInterval {
        return ReportViewUtils.getPeriodDates(for: period)
    }
    
    private func getCompletionStats(for habit: Habit) -> (completed: Int, expected: Int, rate: Double) {
        let period = getPeriodDates(for: selectedPeriod)
        return HabitUtils.getCompletionStats(for: habit, period: period)
    }
}

#Preview {
    ReportScreen()
        .modelContainer(ModelContainer.previewContainer())
}
