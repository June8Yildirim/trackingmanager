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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selectedSection: ReportSection = .habits
    @State private var selectedPeriod: TimePeriod = .week
    @State private var showingReminderSettings = false

    // Cached computed values to avoid recalculating on every render
    @State private var cachedCompletionStats: (completed: Int, total: Int) = (0, 0)

    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }

    enum TimePeriod: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case year = "Year"
    }

    enum ReportSection: String, CaseIterable {
        case habits = "Habits"
        case mood = "Mood"
    }

    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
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
            total += habit.getExpectedCompletions(for: period)
            completed += (habit.completions ?? []).filter { completion in
                period.contains(completion.date) && completion.status == .completed
            }.count
        }

        cachedCompletionStats = (completed, total)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    pickers

                    switch selectedSection {
                    case .habits:
                        habitsReport
                    case .mood:
                        MoodReportView(habits: activeHabits, period: selectedPeriod, colorScheme: colorScheme)
                            .padding(.horizontal)
                    }
                }
                .padding(.bottom, 24)
                .frame(maxWidth: isIPad ? 900 : .infinity)
                .frame(maxWidth: .infinity)
            }
            .background(Color.backgroundPrimary(for: colorScheme))
            .navigationTitle("Reports")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingReminderSettings = true
                    } label: {
                        Image(systemName: "bell")
                    }
                    .accessibilityLabel("Reminders and weekly recap")
                }
            }
            .sheet(isPresented: $showingReminderSettings) {
                SettingsScreen(startAt: .reminders)
            }
            .onAppear { updateCachedStats() }
            .onChange(of: selectedPeriod) { updateCachedStats() }
            .onChange(of: habits.count) { updateCachedStats() }
        }
    }

    // MARK: - Pickers

    private var pickers: some View {
        VStack(spacing: 12) {
            // What to report on
            Picker("Report", selection: $selectedSection.animation(reduceMotion ? nil : .snappy(duration: 0.25))) {
                ForEach(ReportSection.allCases, id: \.self) { section in
                    Text(section.rawValue).tag(section)
                }
            }
            .pickerStyle(.segmented)

            // Time range, shared by both sections
            Picker("Period", selection: $selectedPeriod) {
                ForEach(TimePeriod.allCases, id: \.self) { period in
                    Text("This \(period.rawValue)").tag(period)
                }
            }
            .pickerStyle(.segmented)
            .controlSize(.small)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: - Habits report

    private var habitsReport: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Overview
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Overview")

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: isIPad ? 4 : 2),
                          spacing: 16) {
                    let stats = cachedCompletionStats
                    let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                    StatCard(
                        title: "Completion",
                        icon: "checkmark.circle.fill",
                        iconColor: Ink.fern.color,
                        value: "\(Int(rate * 100))%",
                        subtitle: "\(stats.completed) of \(stats.total) done",
                        colorScheme: colorScheme
                    )

                    if isIPad {
                        StatCard(
                            title: "Active habits",
                            icon: "list.bullet",
                            iconColor: Ink.sky.color,
                            value: "\(activeHabits.count)",
                            subtitle: "Currently tracking",
                            colorScheme: colorScheme
                        )
                    }

                    StatCard(
                        title: "On a streak",
                        icon: "flame.fill",
                        iconColor: Ink.tangerine.color,
                        value: "\(activeHabits.filter { $0.currentStreak >= 2 }.count)",
                        subtitle: "Habits, 2+ days each",
                        colorScheme: colorScheme
                    )

                    StatCard(
                        title: "Best streak",
                        icon: "star.fill",
                        iconColor: Ink.marigold.color,
                        value: "\(activeHabits.map(\.longestStreak).max() ?? 0)",
                        subtitle: "Days in a row",
                        colorScheme: colorScheme
                    )
                }
            }
            .padding(.horizontal)

            // Calendar
            VStack(alignment: .leading, spacing: 12) {
                sectionHeader("Calendar")
                    .padding(.horizontal)

                switch selectedPeriod {
                case .week:
                    WeekCalendarView(habits: activeHabits, colorScheme: colorScheme)
                case .month:
                    MonthCalendarView(habits: activeHabits, colorScheme: colorScheme)
                case .year:
                    HeatmapCalendarView(habits: activeHabits, period: selectedPeriod)
                }
            }

            // Trend (iPad only, as before)
            if isIPad && !activeHabits.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeader("Trend")
                    RepositoryChartCard(
                        title: "Completion trend",
                        icon: "chart.line.uptrend.xyaxis",
                        tint: Ink.tangerine.color,
                        colorScheme: colorScheme
                    ) {
                        HabitCompletionChart(habits: activeHabits, period: selectedPeriod)
                            .frame(height: 250)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.title3.weight(.semibold))
            .foregroundStyle(Color.textPrimary(for: colorScheme))
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    ReportScreen()
        .modelContainer(ModelContainer.previewContainer())
}
