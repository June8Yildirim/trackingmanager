//
//  ReportView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData
import Charts

struct ReportView: View {
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var selectedPeriod: TimePeriod = .week
    @State private var selectedHabit: Habit?
    
    // Cached computed values to avoid recalculating on every render
    @State private var cachedCompletionStats: (completed: Int, total: Int) = (0, 0)
    @State private var cachedAverageMood: Double? = nil
    @State private var cacheKey: String = ""
    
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
    
    private var averageMood: Double? {
        let newCacheKey = "\(selectedPeriod.rawValue)-\(moods.count)-\(Date().timeIntervalSince1970 / 3600)"
        if newCacheKey != cacheKey {
            updateCachedStats()
        }
        return cachedAverageMood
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
            let actualCompletions = habit.completions.filter { completion in
                period.contains(completion.date) && completion.status == .completed
            }.count
            
            total += expectedCompletions
            completed += actualCompletions
        }
        
        cachedCompletionStats = (completed, total)
        
        // Calculate average mood
        let relevantMoods = moods.filter { period.contains($0.moodDate) }
        if !relevantMoods.isEmpty {
            let moodValues = relevantMoods.map { MoodUtils.moodValue(for: $0.moodType) }
            cachedAverageMood = Double(moodValues.reduce(0, +)) / Double(moodValues.count)
        } else {
            cachedAverageMood = nil
        }
        
        cacheKey = "\(selectedPeriod.rawValue)-\(habits.count)-\(moods.count)"
    }
    
    var body: some View {
        NavigationStack {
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
                        if let avgMood = averageMood {
                            StatCard(
                                title: "Mood",
                                icon: "heart.fill",
                                iconColor: .pink,
                                value: String(format: "%.1f", avgMood),
                                subtitle: MoodUtils.getMoodDescription(for: avgMood),
                                colorScheme: colorScheme,
                                emoji: MoodUtils.getMoodEmoji(for: avgMood)
                            )
                        }
                        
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
                        if !moods.isEmpty {
                            RepositoryChartCard(
                                title: "Mood Trends",
                                icon: "heart.circle.fill",
                                colorScheme: colorScheme
                            ) {
                                MoodTrendChart(moods: moods, period: selectedPeriod)
                                    .frame(height: 200)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Reports")
            .background(Color.backgroundPrimary(for: colorScheme))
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
    ReportView()
        .modelContainer(ModelContainer.previewContainer())
}
