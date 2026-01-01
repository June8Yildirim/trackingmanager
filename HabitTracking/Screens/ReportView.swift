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
        let period = getPeriodDates(for: selectedPeriod)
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
            let moodValues = relevantMoods.map { mood -> Int in
                switch mood.moodType {
                case .verySad: return 1
                case .sad: return 2
                case .neutral: return 3
                case .happy: return 4
                case .veryHappy: return 5
                }
            }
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
                                subtitle: getMoodDescription(for: avgMood),
                                colorScheme: colorScheme,
                                emoji: getMoodEmoji(for: avgMood)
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
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
        case .month:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        case .year:
            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
        }
    }
    
    private func getMoodEmoji(for value: Double) -> String {
        switch value {
        case 4.5...5.0: return "😄"
        case 3.5..<4.5: return "😊"
        case 2.5..<3.5: return "😐"
        case 1.5..<2.5: return "😔"
        default: return "😢"
        }
    }
    
    private func getMoodDescription(for value: Double) -> String {
        switch value {
        case 4.5...5.0: return "Very Happy"
        case 3.5..<4.5: return "Happy"
        case 2.5..<3.5: return "Neutral"
        case 1.5..<2.5: return "Sad"
        default: return "Very Sad"
        }
    }
    
    private func getCompletionStats(for habit: Habit) -> (completed: Int, expected: Int, rate: Double) {
        let period = getPeriodDates(for: selectedPeriod)
        let expected = habit.getExpectedCompletions(for: period)
        let completed = habit.completions.filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        
        return (completed, expected, rate)
    }
}

// MARK: - Repository Style Card Components

struct StatCard: View {
    let title: String
    let icon: String
    let iconColor: Color
    let value: String
    let subtitle: String
    let colorScheme: ColorScheme
    var emoji: String? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.title3)
                Spacer()
                if let emoji = emoji {
                    Text(emoji)
                        .font(.title2)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .fontWeight(.medium)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundSecondary(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.border(for: colorScheme), lineWidth: 1)
        )
        .shadow(color: Color.shadow(for: colorScheme), radius: 8, x: 0, y: 2)
    }
}

struct RepositoryHabitCard: View {
    let habit: Habit
    let period: ReportView.TimePeriod
    let colorScheme: ColorScheme
    
    @State private var cachedGrid: [Bool] = []
    @State private var cachedStats: (completed: Int, expected: Int, rate: Double) = (0, 0, 0)
    @State private var cacheKey: String = ""
    
    private var periodInterval: DateInterval {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .month:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        case .year:
            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
        default:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        }
    }
    
    private var completionStats: (completed: Int, expected: Int, rate: Double) {
        let newKey = "\(habit.id)-\(period.rawValue)-\(habit.completions.count)"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedStats
    }
    
    private var completionGrid: [Bool] {
        let newKey = "\(habit.id)-\(period.rawValue)-\(habit.completions.count)"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedGrid
    }
    
     private func updateCache() {
        let calendar = Calendar.current
        let period = periodInterval
        let expected = habit.getExpectedCompletions(for: period)
        let completed = habit.completions.filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        cachedStats = (completed, expected, rate)
        
        // Optimize grid computation by pre-filtering completions
        let relevantCompletions = habit.completions.filter { completion in
            completion.status == .completed
        }
        let completionDates = Set(relevantCompletions.map { calendar.startOfDay(for: $0.date) })
        
        print("🔍 RepositoryHabitCard.updateCache - \(habit.name):")
        print("  Period: \(self.period)")
        print("  Completed: \(completed), Expected: \(expected)")
        print("  Total completions in habit: \(habit.completions.count)")
        print("  Relevant completions: \(relevantCompletions.count)")
        print("  Completion dates: \(completionDates.count)")
        
        if self.period == .month {
            var grid: [Bool] = []
            let now = Date()
            
            for dayOffset in -29...0 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                    let dayStart = calendar.startOfDay(for: date)
                    let hasCompletion = completionDates.contains(dayStart)
                    grid.append(hasCompletion)
                }
            }
            cachedGrid = grid
            print("  Grid count: \(grid.count), Filled: \(grid.filter { $0 }.count)")
        } else if self.period == .year {
            var grid: [Bool] = []
            let now = Date()
            let yearStart = calendar.dateInterval(of: .year, for: now)?.start ?? now
            var currentDate = yearStart
            
            while currentDate <= now {
                let weekStart = calendar.startOfDay(for: currentDate)
                let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
                
                // Check if any completion exists in this week
                let hasCompletion = completionDates.contains { completionDate in
                    completionDate >= weekStart && completionDate < weekEnd
                }
                
                grid.append(hasCompletion)
                currentDate = calendar.date(byAdding: .day, value: 7, to: currentDate) ?? currentDate
            }
            cachedGrid = grid
            print("  Grid count: \(grid.count), Filled: \(grid.filter { $0 }.count)")
        } else {
            cachedGrid = []
        }
        
        cacheKey = "\(habit.id)-\(self.period.rawValue)-\(habit.completions.count)"
    }
       
    
    var body: some View {
        let stats = completionStats
        let grid = completionGrid
        let columns = period == .month ? 7 : (period == .year ? 26 : 7)
        
        let _ = {
            print("🔍 RepositoryHabitCard Debug - \(habit.name):")
            print("  📊 Period: \(period.rawValue)")
            print("  ✅ Stats: completed=\(stats.completed), expected=\(stats.expected), rate=\(stats.rate)")
            print("  📊 Grid count: \(grid.count)")
            print("  📊 Grid filled squares: \(grid.filter { $0 }.count)")
            print("  📊 Columns: \(columns)")
        }()
        
        return VStack(alignment: .leading, spacing: 1) {
            // Header with icon and title
            HStack(spacing: 2) {
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title2)
                    .frame(width: 32, height: 32)
                
                Text(habit.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Spacer()
            }
            
            // Stats row
            HStack(spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.subheadline)
                    Text("\(stats.completed)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                }
                
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.subheadline)
                    Text("\(habit.currentStreak)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                }
                
                Spacer()
            }
            
            // Completion grid (like heatmap calendar)
            VStack(alignment: .leading, spacing: 6) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: columns), spacing: 4) {
                    ForEach(0..<grid.count, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(grid[index] ? habit.swiftUIColor : Color.gray.opacity(colorScheme == .dark ? 0.3 : 0.2))
                            .frame(width: 14, height: 14)
                    }
                }
            }
            
//            // Completion button
//            Button(action: {}) {
//                HStack {
//                    Image(systemName: "checkmark")
//                        .font(.headline)
//                    Text("Completed")
//                        .fontWeight(.semibold)
//                }
//                .frame(maxWidth: .infinity)
//                .padding(.vertical, 12)
//                .background(habit.swiftUIColor)
//                .foregroundColor(.white)
//                .cornerRadius(10)
//            }
//            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundPrimary(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.backgroundTertiaryColor(for: colorScheme), lineWidth: 1)
        )
        .onAppear {
            updateCache()
        }
    }
}

struct StreakRepositoryCard: View {
    let habit: Habit
    let rank: Int
    let colorScheme: ColorScheme
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Text("\(rank)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(habit.swiftUIColor)
            }
            
            // Habit icon
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title3)
            }
            
            // Habit info
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Text(habit.category.displayName)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary(for: colorScheme))

            }
            
            Spacer()
            
            // Streak info
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                    Text("\(habit.currentStreak)")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                
                Text("days")
                    .font(.caption2)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.backgroundPrimary(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.backgroundTertiaryColor(for: colorScheme).opacity(0.1), lineWidth: 1)
        )
        .shadow(color: Color.shadow(for: colorScheme), radius: 5, x: 0, y: 2)
    }
}

struct RepositoryChartCard<Content: View>: View {
    let title: String
    let icon: String
    let colorScheme: ColorScheme
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(Color.blue)
                    .font(.title3)
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            content
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.backgroundPrimary(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.backgroundTertiaryColor(for: colorScheme), lineWidth: 1)
        )
        .shadow(color: Color.shadow(for: colorScheme), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Chart Components

struct HabitCompletionChart: View {
    let habits: [Habit]
    let period: ReportView.TimePeriod
    
    @Environment(\.colorScheme) private var colorScheme
    @State private var cachedChartData: [(day: Date, count: Int)] = []
    @State private var cacheKey: String = ""
    
    private var chartData: [(day: Date, count: Int)] {
        let newKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + $1.completions.count })"
        if newKey != cacheKey {
            updateChartCache()
        }
        return cachedChartData
    }
    
    private func updateChartCache() {
        let calendar = Calendar.current
        let periodInterval = getPeriodDates(for: period)
        
        // Pre-filter completions for better performance
        let allCompletions = habits.flatMap { habit in
            habit.completions.filter { $0.status == .completed }
                .map { calendar.startOfDay(for: $0.date) }
        }
        
        // Group by date
        var completionCounts: [Date: Int] = [:]
        for date in allCompletions {
            completionCounts[date, default: 0] += 1
        }
        
        var data: [(Date, Int)] = []
        var currentDate = periodInterval.start
        
        // Limit iterations for year view to avoid too many days
        let maxDays = period == .year ? 52 : Int(periodInterval.duration / 86400) // 52 weeks for year
        var dayCount = 0
        
        while currentDate <= periodInterval.end && dayCount < maxDays {
            let dayStart = calendar.startOfDay(for: currentDate)
            let count = completionCounts[dayStart] ?? 0
            data.append((dayStart, count))
            
            let increment = period == .year ? 7 : 1 // Weekly for year, daily for others
            currentDate = calendar.date(byAdding: .day, value: increment, to: currentDate) ?? currentDate
            dayCount += increment
        }
        
        cachedChartData = data
        cacheKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + $1.completions.count })"
    }
    
    var body: some View {
        if #available(iOS 16.0, *) {
            Chart {
                ForEach(chartData, id: \.day) { data in
                    LineMark(
                        x: .value("Day", data.day, unit: .day),
                        y: .value("Completions", data.count)
                    )
                    .foregroundStyle(.blue)
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Day", data.day, unit: .day),
                        y: .value("Completions", data.count)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue.opacity(0.3), .blue.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .onAppear {
                updateChartCache()
            }
        } else {
            VStack {
                Text("Chart requires iOS 16+")
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
        }
    }
    
    private func getPeriodDates(for period: ReportView.TimePeriod) -> DateInterval {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
        case .month:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        case .year:
            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
        }
    }
}

struct MoodTrendChart: View {
    let moods: [Mood]
    let period: ReportView.TimePeriod
    
    private var chartData: [(date: Date, value: Int)] {
        let periodInterval = getPeriodDates(for: period)
        
        return moods.filter { periodInterval.contains($0.moodDate) }
            .sorted { $0.moodDate < $1.moodDate }
            .map { mood -> (Date, Int) in
                let value: Int
                switch mood.moodType {
                case .verySad: value = 1
                case .sad: value = 2
                case .neutral: value = 3
                case .happy: value = 4
                case .veryHappy: value = 5
                }
                return (mood.moodDate, value)
            }
    }
    
    var body: some View {
        if #available(iOS 16.0, *) {
            Chart {
                ForEach(chartData, id: \.date) { data in
                    LineMark(
                        x: .value("Date", data.date),
                        y: .value("Mood", data.value)
                    )
                    .foregroundStyle(.pink)
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("Date", data.date),
                        y: .value("Mood", data.value)
                    )
                    .foregroundStyle(.pink)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: [1, 2, 3, 4, 5]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            Text(getMoodEmoji(for: intValue))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
        } else {
            VStack {
                Text("Chart requires iOS 16+")
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func getMoodEmoji(for value: Int) -> String {
        switch value {
        case 5: return "😄"
        case 4: return "😊"
        case 3: return "😐"
        case 2: return "😔"
        default: return "😢"
        }
    }
    
    private func getPeriodDates(for period: ReportView.TimePeriod) -> DateInterval {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .week:
            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
        case .month:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        case .year:
            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
        }
    }
}

// MARK: - Week Calendar View

struct WeekCalendarView: View {
    let habits: [Habit]
    let colorScheme: ColorScheme
    
    @State private var selectedWeek: Date = Date()
    private let calendar = Calendar.current
    
    private var weekInterval: DateInterval {
        calendar.dateInterval(of: .weekOfYear, for: selectedWeek) ?? DateInterval(start: selectedWeek, end: selectedWeek)
    }
    
    private var weekDays: [Date] {
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: selectedWeek) else { return [] }
        var days: [Date] = []
        var currentDate = interval.start
        
        for _ in 0..<7 {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private var weekRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        if let first = weekDays.first, let last = weekDays.last {
            let yearFormatter = DateFormatter()
            yearFormatter.dateFormat = "yyyy"
            
            if yearFormatter.string(from: first) == yearFormatter.string(from: last) {
                return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
            } else {
                return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
            }
        }
        return ""
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    private var weekNavigationHeader: some View {
        HStack {
            Button(action: {
                selectedWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: selectedWeek) ?? selectedWeek
            }) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                Text(weekRangeText)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Text("Week View")
                    .font(.caption)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
            
            Spacer()
            
            Button(action: {
                selectedWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: selectedWeek) ?? selectedWeek
            }) {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(Color.textSecondary(for: colorScheme))
            Text("No active habits")
                .font(.headline)
                .foregroundColor(Color.textSecondary(for: colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    var body: some View {
        
        return VStack(spacing: 16) {
            weekNavigationHeader
            
            if habits.isEmpty {
                emptyStateView
            } else {
                habitsListView
            }
        }
    }
    
    private var habitsListView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(habits, id: \.id) { habit in
                    WeekHabitRowView(
                        habit: habit,
                        weekDays: weekDays,
                        colorScheme: colorScheme,
                        isCompleted: isCompleted
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Week Habit Row View

struct WeekHabitRowView: View {
    let habit: Habit
    let weekDays: [Date]
    let colorScheme: ColorScheme
    let isCompleted: (Habit, Date) -> Bool
    
    private let calendar = Calendar.current
    
    private var completedCount: Int {
        weekDays.filter { isCompleted(habit, $0) }.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Habit header
            HStack(spacing: 12) {
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title3)
                    .frame(width: 32, height: 32)
                
                Text(habit.name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Spacer()
                
                Text("\(completedCount)/7")
                    .font(.subheadline)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
            
            // Week days grid
            HStack(spacing: 8) {
                ForEach(weekDays, id: \.self) { date in
                    WeekDayView(
                        habit: habit,
                        date: date,
                        colorScheme: colorScheme,
                        isCompleted: isCompleted(habit, date)
                    )
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.backgroundPrimary(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryBorderLight.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Week Day View

struct WeekDayView: View {
    let habit: Habit
    let date: Date
    let colorScheme: ColorScheme
    let isCompleted: Bool
    
    private let calendar = Calendar.current
    
    private var isToday: Bool {
        calendar.isDate(date, inSameDayAs: Date())
    }
    
    private var dayNumber: Int {
        calendar.component(.day, from: date)
    }
    
    private var dayName: String {
        calendar.shortWeekdaySymbols[calendar.component(.weekday, from: date) - 1]
    }
    
    private var fillColor: Color {
        if isCompleted {
            return habit.swiftUIColor
        } else if isToday {
            return habit.swiftUIColor.opacity(0.2)
        } else {
            return colorScheme == .light ? Color.lightBackgroundSec : Color.darkBackgroundSec
        }
    }
    
    var body: some View {
        VStack(spacing: 6) {
            Text(dayName)
                .font(.caption2)
                .foregroundColor(Color.textSecondary(for: colorScheme))
            
            ZStack {
                Circle()
                    .fill(fillColor)
                    .frame(width: 44, height: 44)
                
                if isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.caption)
                        .fontWeight(.bold)
                } else {
                    Text("\(dayNumber)")
                        .font(.subheadline)
                        .fontWeight(isToday ? .bold : .regular)
                        .foregroundColor(isToday ? habit.swiftUIColor : Color.textPrimary(for: colorScheme))
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Month Calendar View

struct MonthCalendarView: View {
    let habits: [Habit]
    let colorScheme: ColorScheme
    
    @State private var selectedMonth: Date = Date()
    private let calendar = Calendar.current
    
    private var monthInterval: DateInterval {
        calendar.dateInterval(of: .month, for: selectedMonth) ?? DateInterval(start: selectedMonth, end: selectedMonth)
    }
    
    private var daysInMonth: [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: selectedMonth) else { return [] }
        var days: [Date] = []
        var currentDate = interval.start
        
        while currentDate < interval.end {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedMonth)
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    private func getHabitAbbreviation(_ habit: Habit) -> String {
        let words = habit.name.split(separator: " ")
        if words.count >= 2 {
            return String(words[0].prefix(1)) + String(words[1].prefix(1))
        } else {
            return String(habit.name.prefix(3)).capitalized
        }
    }
    
    private var monthNavigationHeader: some View {
        HStack {
            Button(action: {
                selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
            }) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(monthName)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.textPrimary(for: colorScheme))
            
            Spacer()
            
            Button(action: {
                selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
            }) {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(Color.textSecondary(for: colorScheme))
            Text("No active habits")
                .font(.headline)
                .foregroundColor(Color.textSecondary(for: colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    var body: some View {
        
        return VStack(spacing: 16) {
            monthNavigationHeader
            
            if habits.isEmpty {
                emptyStateView
            } else {
                monthCalendarGrid
            }
        }
    }
    
    private func getCompletionStats(for habit: Habit) -> (completed: Int, expected: Int, rate: Double) {
        let period = monthInterval
        let expected = habit.getExpectedCompletions(for: period)
        let completed = habit.completions.filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        
        return (completed, expected, rate)
    }
    
    private var monthCalendarGrid: some View {
        let sortedHabits = habits.sorted(by: { habit1, habit2 in
            let stats1 = getCompletionStats(for: habit1)
            let stats2 = getCompletionStats(for: habit2)
            return stats1.completed > stats2.completed
        })
        
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Habit Completions")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    Spacer()
                }
                .padding(.horizontal)
                
                // Repository-style 2-column grid view
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(sortedHabits, id: \.id) { habit in
                        RepositoryHabitCard(
                            habit: habit,
                            period: .month,
                            colorScheme: colorScheme
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Month Day Column

struct MonthDayColumn: View {
    let daysInMonth: [Date]
    let colorScheme: ColorScheme
    let calendar: Calendar
    
    var body: some View {
        VStack(spacing: 2) {
            Text("Day")
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(Color.textSecondary(for: colorScheme))
                .frame(width: 30, height: 24)
                .padding(.bottom, 4)
            
            ForEach(daysInMonth, id: \.self) { date in
                let day = calendar.component(.day, from: date)
                let isToday = calendar.isDate(date, inSameDayAs: Date())
                
                Text("\(day)")
                    .font(.caption2)
                    .fontWeight(isToday ? .bold : .regular)
                    .foregroundColor(isToday ? .blue : Color.textPrimary(for: colorScheme))
                    .frame(width: 30, height: 10)
            }
        }
        .padding(.trailing, 8)
    }
}

// MARK: - Month Habit Column
struct MonthHabitColumn: View {
    let habit: Habit
    let daysInMonth: [Date]
    let colorScheme: ColorScheme
    let calendar: Calendar
    let isCompleted: (Habit, Date) -> Bool
    let abbreviation: String
    
    var body: some View {
        VStack(spacing: 2) {
            VStack(spacing: 2) {
                Image(systemName: habit.icon)
                    .font(.caption)
                    .foregroundColor(habit.swiftUIColor)
                    .frame(height: 12)
                
                Text(abbreviation)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 30, height: 24)
            .padding(.bottom, 4)
            
            ForEach(daysInMonth, id: \.self) { date in
                let completed = isCompleted(habit, date)
                RoundedRectangle(cornerRadius: 2)
                    .fill(completed ? habit.swiftUIColor : Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.15))
                    .frame(width: 10, height: 10)
            }
        }
        .padding(.trailing, 4)
    }
}

// MARK: - Year Calendar Grid View

struct YearCalendarGridView: View {
    let habits: [Habit]
    let colorScheme: ColorScheme
    
    @State private var selectedYear: Int
    @State private var selectedMonth: Int = 1
    
    private let calendar = Calendar.current
    private let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    private let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }()
    
    init(habits: [Habit], colorScheme: ColorScheme) {
        self.habits = habits
        self.colorScheme = colorScheme
        let now = Date()
        let components = Calendar.current.dateComponents([.year], from: now)
        _selectedYear = State(initialValue: components.year ?? Calendar.current.component(.year, from: now))
    }
    
    private var yearStart: Date {
        var components = DateComponents()
        components.year = selectedYear
        components.month = 1
        components.day = 1
        return calendar.date(from: components) ?? Date()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Year navigation header
            HStack {
                Button(action: { selectedYear -= 1 }) {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                        .padding(8)
                        .background(Color.backgroundSecondary(for: colorScheme))
                        .clipShape(Circle())
                }
                
                Spacer()
                
                Text("\(selectedYear)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Spacer()
                
                Button(action: { selectedYear += 1 }) {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                        .padding(8)
                        .background(Color.backgroundSecondary(for: colorScheme))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            
            // Months grid
            ScrollView {
                LazyVStack(spacing: 20) {
                    ForEach(1...12, id: \.self) { month in
                        MonthCalendarGrid(
                            habits: habits,
                            year: selectedYear,
                            month: month,
                            colorScheme: colorScheme
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
    }
}

struct MonthCalendarGrid: View {
    let habits: [Habit]
    let year: Int
    let month: Int
    let colorScheme: ColorScheme
    
    private let calendar = Calendar.current
    
    private var monthDate: Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        return calendar.date(from: components) ?? Date()
    }
    
    private var monthInterval: DateInterval {
        calendar.dateInterval(of: .month, for: monthDate) ?? DateInterval(start: monthDate, end: monthDate)
    }
    
    private var daysInMonth: [Date] {
        guard let interval = calendar.dateInterval(of: .month, for: monthDate) else { return [] }
        var days: [Date] = []
        var currentDate = interval.start
        
        while currentDate < interval.end {
            days.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return days
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: monthDate)
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    private func getHabitAbbreviation(_ habit: Habit) -> String {
        let words = habit.name.split(separator: " ")
        if words.count >= 2 {
            return String(words[0].prefix(1)) + String(words[1].prefix(1))
        } else {
            return String(habit.name.prefix(3)).capitalized
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Month header
            HStack {
                Text(monthName)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                Spacer()
            }
            .padding(.bottom, 12)
            
            if habits.isEmpty {
                Text("No active habits")
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .padding()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        // Day number column
                        VStack(spacing: 2) {
                            // Header
                            Text("Day")
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(Color.textSecondary(for: colorScheme))
                                .frame(width: 30, height: 24)
                                .padding(.bottom, 4)
                            
                            // Day numbers
                            ForEach(daysInMonth, id: \.self) { date in
                                let day = calendar.component(.day, from: date)
                                let isToday = calendar.isDate(date, inSameDayAs: Date())
                                
                                Text("\(day)")
                                    .font(.caption2)
                                    .fontWeight(isToday ? .bold : .regular)
                                    .foregroundColor(isToday ? .blue : Color.textPrimary(for: colorScheme))
                                    .frame(width: 30, height: 10)
                            }
                        }
                        .padding(.trailing, 8)
                        
                        // Habit columns
                        ForEach(habits, id: \.id) { habit in
                            YearHabitColumn(
                                habit: habit,
                                daysInMonth: daysInMonth,
                                colorScheme: colorScheme,
                                calendar: calendar,
                                isCompleted: { h, d in self.isCompleted(habit: h, date: d) },
                                abbreviation: getHabitAbbreviation(habit)
                            )
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.backgroundPrimary(for: colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryBorderLight.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Year Habit Column

struct YearHabitColumn: View {
    let habit: Habit
    let daysInMonth: [Date]
    let colorScheme: ColorScheme
    let calendar: Calendar
    let isCompleted: (Habit, Date) -> Bool
    let abbreviation: String
    
    var body: some View {
        VStack(spacing: 2) {
            // Habit header
            VStack(spacing: 2) {
                Image(systemName: habit.icon)
                    .font(.caption)
                    .foregroundColor(habit.swiftUIColor)
                    .frame(height: 12)
                
                Text(abbreviation)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 30, height: 24)
            .padding(.bottom, 4)
            
            // Completion squares
            ForEach(daysInMonth, id: \.self) { date in
                let completed = isCompleted(habit, date)
                let isToday = calendar.isDate(date, inSameDayAs: Date())
                
                RoundedRectangle(cornerRadius: 2)
                    .fill(completed ? habit.swiftUIColor : Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.15))
                    .frame(width: 10, height: 10)
                    .overlay(
                        Group {
                            if isToday && !completed {
                                RoundedRectangle(cornerRadius: 2)
                                    .stroke(habit.swiftUIColor.opacity(0.5), lineWidth: 1)
                            }
                        }
                    )
            }
        }
        .padding(.trailing, 4)
    }
}

#Preview {
    ReportView()
        .modelContainer(ModelContainer.previewContainer())
}
