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

    @Query(sort: \Mood.moodDate) private var moods: [Mood]
    /// 0 = this week / month, -1 = the one before, …
    @State private var offset = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    content
                }
                .padding(.bottom, 24)
                .frame(maxWidth: isIPad ? 760 : .infinity)
                .frame(maxWidth: .infinity)
            }
            .background(Color.backgroundPrimary(for: colorScheme))
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingReminderSettings) {
                SettingsScreen(startAt: .reminders)
            }
            .onAppear {
                updateCachedStats()
                #if DEBUG
                // Debug builds: `-reportSection Mood -reportPeriod Month` open a report directly
                if let s = UserDefaults.standard.string(forKey: "reportSection"), let v = ReportSection(rawValue: s) { selectedSection = v }
                if let p = UserDefaults.standard.string(forKey: "reportPeriod"), let v = TimePeriod(rawValue: p) { selectedPeriod = v }
                // `-reportBack 1` opens the period before (after the period change resets it)
                let back = UserDefaults.standard.integer(forKey: "reportBack")
                if back > 0 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { offset = -back } }
                #endif
            }
            .onChange(of: selectedPeriod) { offset = 0; updateCachedStats() }
            .onChange(of: habits.count) { updateCachedStats() }
        }
    }

    // MARK: - Header: tab rail + period + headline + chart

    private var weekRange: ReportRange { .week(offset: offset) }
    private var monthRange: ReportRange { .month(offset: offset) }
    private var moodRange: ReportRange { selectedPeriod == .week ? weekRange : monthRange }
    private var yearRange: ReportRange { .year(offset: offset) }

    private var periodTitle: String {
        switch selectedPeriod {
        case .week: weekRange.weekTitle
        case .month: monthRange.monthTitle
        case .year: yearRange.start.formatted(.dateTime.year())
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            ReportTabRail(section: $selectedSection, period: $selectedPeriod)
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 4) {
                    Text(periodTitle)
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    stepButton("chevron.left", label: "Previous") { offset -= 1 }
                    stepButton("chevron.right", label: "Next") { offset += 1 }
                        .disabled(offset >= 0)
                    stepButton("bell", label: "Reminders and weekly recap") { showingReminderSettings = true }
                        .foregroundStyle(Color.accent)
                }
                headerStory
            }
            .padding(.trailing, 16)
            .padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 8)
        .animation(reduceMotion ? nil : .snappy, value: offset)
    }

    @ViewBuilder
    private var headerStory: some View {
        switch (selectedSection, selectedPeriod) {
        case (.habits, .week):
            let report = WeekReport(habits: habits, range: weekRange)
            ReportHeadline(title: report.title, subtitle: report.subtitle)
            WeekBars(report: report)
        case (.habits, .month):
            let report = MonthReport(habits: habits, range: monthRange, previous: .month(offset: offset - 1))
            MonthCalendarHeader(habits: habits, report: report)
        case (.mood, .week), (.mood, .month):
            let report = MoodDaysReport(moods: moods, habits: habits, range: moodRange)
            ReportHeadline(title: report.title, subtitle: report.subtitle)
            if !report.days.isEmpty { MoodDotPlot(report: report) }
        case (.habits, .year):
            let report = YearReport(habits: habits, year: yearRange)
            ReportHeadline(title: report.title, subtitle: report.subtitle)
            YearBars(rates: report.monthRates, months: report.months, shares: report.monthShares)
        case (.mood, .year):
            let report = MoodYearReport(moods: moods, habits: habits, year: yearRange)
            ReportHeadline(title: report.title, subtitle: report.subtitle)
            if !report.all.days.isEmpty {
                YearBars(rates: report.goodShare, months: report.months, tint: Ink.fern.color)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch (selectedSection, selectedPeriod) {
        case (.habits, .week):
            WeekReportBody(report: WeekReport(habits: habits, range: weekRange))
                .padding(.horizontal, 16)
        case (.habits, .month):
            MonthReportBody(report: MonthReport(habits: habits, range: monthRange, previous: .month(offset: offset - 1)))
                .padding(.horizontal, 16)
        case (.mood, .week), (.mood, .month):
            VStack(alignment: .leading, spacing: 20) {
                MoodDaysReportBody(report: MoodDaysReport(moods: moods, habits: habits, range: moodRange))
                // The AI summary, written summary, trend, tags and notes from the original report
                MoodReportView(habits: activeHabits, period: selectedPeriod, colorScheme: colorScheme,
                               interval: interval(moodRange), embedded: true)
            }
            .padding(.horizontal, 16)
        case (.habits, .year):
            YearReportBody(report: YearReport(habits: habits, year: yearRange))
                .padding(.horizontal, 16)
        case (.mood, .year):
            VStack(alignment: .leading, spacing: 20) {
                MoodDaysReportBody(report: MoodYearReport(moods: moods, habits: habits, year: yearRange).all)
                MoodReportView(habits: activeHabits, period: .year, colorScheme: colorScheme,
                               interval: interval(yearRange), embedded: true)
            }
            .padding(.horizontal, 16)
        }
    }

    /// A report range as a DateInterval (end = the day after the last day).
    private func interval(_ range: ReportRange) -> DateInterval {
        let end = Calendar.current.date(byAdding: .day, value: 1, to: range.end) ?? range.end
        return DateInterval(start: range.start, end: end)
    }

    private func stepButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .frame(width: 36, height: 36)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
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

// MARK: - Tab rail

/// The dark rail on the left of the header: Habits / Mood, then Week / Month / Year, as
/// vertical tabs. The chosen tab lifts out in the page colour.
struct ReportTabRail: View {
    @Binding var section: ReportScreen.ReportSection
    @Binding var period: ReportScreen.TimePeriod
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var namespace

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                ForEach(ReportScreen.ReportSection.allCases, id: \.self) { item in
                    tab(item.rawValue, isOn: section == item, id: "section") { section = item }
                }
            }
            VStack(spacing: 4) {
                ForEach(ReportScreen.TimePeriod.allCases, id: \.self) { item in
                    tab(item.rawValue, isOn: period == item, id: "period") { period = item }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .frame(width: 34)
        .frame(maxHeight: .infinity, alignment: .top)
        // The theme's card colour with its hairline, like every other surface in the app
        .background(Color.cardBackground(for: colorScheme),
                    in: UnevenRoundedRectangle(bottomTrailingRadius: 14, topTrailingRadius: 14, style: .continuous))
        .overlay(
            UnevenRoundedRectangle(bottomTrailingRadius: 14, topTrailingRadius: 14, style: .continuous)
                .strokeBorder(AppTheme.rule(colorScheme), lineWidth: 1)
        )
    }

    private func tab(_ title: String, isOn: Bool, id: String, select: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { select() }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .fixedSize()
                .rotationEffect(.degrees(-90))
                .frame(width: 28, height: CGFloat(title.count) * 7 + 22)
                .foregroundStyle(isOn ? Color.white : Color.textSecondary(for: colorScheme))
                .background {
                    if isOn {
                        // The chosen tab is filled with the accent, sliding between tabs
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.accent.gradient)
                            .shadow(color: Color.accent.opacity(0.45), radius: 6, y: 2)
                            .matchedGeometryEffect(id: id, in: namespace)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}


#Preview {
    ReportScreen()
        .modelContainer(ModelContainer.previewContainer())
}
