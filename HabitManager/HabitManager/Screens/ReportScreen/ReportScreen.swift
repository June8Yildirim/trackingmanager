//
//  ReportScreen.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftData
import SwiftUI

enum TimeFrame: String, CaseIterable {
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
}
#Preview {
    do {
        // Create a temporary in-memory container for preview
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
            HabitSkipping.self,
            HabitReminder.self,
            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
            configurations: config
        )

        return ReportScreen()
            .environment(MoodTracker(modelContext: container.mainContext))
            .preferredColorScheme(.dark)
    } catch {
        fatalError("Failed to create model container for preview: \(error)")
    }
}

struct ReportScreen: View {

    @Environment(MoodTracker.self) private var moodTracker
    @Environment(\.colorScheme) private var colorScheme

    @Query private var moods: [Mood]
    @Query private var habits: [Habit]
    @State private var selectedTimeFrame: TimeFrame = .monthly
    @State private var selectedDate: Date = Date()
    @State private var isDisplayHistory: Bool = false

    var body: some View {
            ZStack {
                Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
                
                ScrollView {
                    PrimaryCardStyle {
                        VStack(spacing: 24) {
                            
                            // Time Frame Picker
                            Picker("Time Frame", selection: $selectedTimeFrame) {
                                ForEach(TimeFrame.allCases, id: \.self) {
                                    timeFrame in
                                    Text(timeFrame.rawValue).tag(timeFrame)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                            .padding(.horizontal)
                        }
                        // Date Navigation
                        timeFrameNavigationView
                        
                        // Overall Stats
                        overallStatsSection
                        
                        //                    // Mood Analysis
                        //                    moodAnalysisSection
                        //
                        // Goal Progress
                        goalProgressSection
                        //
                        //                    // Mood-Goal Correlation
                        //                    moodGoalCorrelationSection
                        //
                        //                    // Insights & Recommendations
                        //                    insightsSection
                        //
                        AnalyticsDashboard()
                        
                    }
                    .background(Color.clear)
                }
                
            
        }
    }

    //
    //#Preview {
    //    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    //    let container = try! ModelContainer(for: Habit.self, configurations: config)
    //    ReportView()
    //        .modelContainer(container)
    //        .preferredColorScheme(.dark)
    //}
    //struct ReportView: View {
    //    @Environment(MoodTracker.self) private var moodTracker
    //    @Environment(\.colorScheme) private var colorScheme
    //    let goals: [SampleGoal] = sampleGoals
    //
    //    @State private var selectedTimeFrame: TimeFrame = .monthly
    //    @State private var selectedDate: Date = Date()
    //
    //    enum TimeFrame: String, CaseIterable {
    //        case weekly = "Weekly"
    //        case monthly = "Monthly"
    //        case quarterly = "Quarterly"
    //    }
    //
    //    var body: some View {
    //        ZStack {
    //            Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
    //
    //            ScrollView {
    //                PrimaryCardStyle {
    //                    VStack(spacing: 24) {
    //
    //                        // Time Frame Picker
    //                        Picker("Time Frame", selection: $selectedTimeFrame) {
    //                            ForEach(TimeFrame.allCases, id: \.self) {
    //                                timeFrame in
    //                                Text(timeFrame.rawValue).tag(timeFrame)
    //                            }
    //                        }
    //                        .pickerStyle(SegmentedPickerStyle())
    //                        .padding(.horizontal)
    //                    }
    //                    // Date Navigation
    //                    timeFrameNavigationView
    //
    //                    // Overall Stats
    //                    overallStatsSection
    //
    //                    // Mood Analysis
    //                    moodAnalysisSection
    //
    //                    // Goal Progress
    //                    goalProgressSection
    //
    //                    // Mood-Goal Correlation
    //                    moodGoalCorrelationSection
    //
    //                    // Insights & Recommendations
    //                    insightsSection
    //    //
    //                        AnalyticsDashboard()
    //                }
    //                .background(Color.clear)
    //
    //            }
    //            .navigationTitle("Progress Report")
    //        }
    //
    //    }
    //
    //    // MARK: - Time Frame Navigation
    private var timeFrameNavigationView: some View {
        GradientCardViewStyle {

            HStack {
                Button(action: moveToPreviousPeriod) {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                }

                Text(periodTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity)

                Button(action: moveToNextPeriod) {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                }
                .disabled(selectedDate >= Date())
            }
            .padding(.horizontal)
        }
    }

    private var periodTitle: String {
        let formatter = DateFormatter()
        switch selectedTimeFrame {
        case .weekly:
            formatter.dateFormat = "MMM d"
            let start = selectedDate.startOfWeek
            let end = selectedDate.endOfWeek
            return
                "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        case .monthly:
            formatter.dateFormat = "MMMM yyyy"
            return formatter.string(from: selectedDate)
        case .quarterly:
            let quarter =
                (Calendar.current.component(.month, from: selectedDate) - 1) / 3
                + 1
            formatter.dateFormat = "yyyy"
            return "Q\(quarter) \(formatter.string(from: selectedDate))"
        }
    }

    private func moveToPreviousPeriod() {
        switch selectedTimeFrame {
        case .weekly:
            selectedDate = Calendar.current.date(
                byAdding: .weekOfYear,
                value: -1,
                to: selectedDate
            )!
        case .monthly:
            selectedDate = Calendar.current.date(
                byAdding: .month,
                value: -1,
                to: selectedDate
            )!
        case .quarterly:
            selectedDate = Calendar.current.date(
                byAdding: .month,
                value: -3,
                to: selectedDate
            )!
        }
    }

    private func moveToNextPeriod() {
        switch selectedTimeFrame {
        case .weekly:
            selectedDate = Calendar.current.date(
                byAdding: .weekOfYear,
                value: 1,
                to: selectedDate
            )!
        case .monthly:
            selectedDate = Calendar.current.date(
                byAdding: .month,
                value: 1,
                to: selectedDate
            )!
        case .quarterly:
            selectedDate = Calendar.current.date(
                byAdding: .month,
                value: 3,
                to: selectedDate
            )!
        }
    }

    // MARK: - Overall Stats
    private var overallStatsSection: some View {
        GradientCardViewStyle {

            VStack(alignment: .leading, spacing: 16) {
                Text("Overall Summary")
                    .font(.title2)
                    .fontWeight(.bold)

                let moodStats = moodTracker.getMonthlyMoodStats(
                    month: selectedDate
                )
                let goalStats = calculateGoalStats()

                HStack(spacing: 12) {
                    StatCard(
                        title: "Mood Logs",
                        value: "\(moodStats.total)",
                        subtitle: "\(moodStats.positive) positive",
                        color: .blue,
                        icon: "face.smiling"
                    )

                    StatCard(
                        title: "Goals",
                        value: "\(goalStats.completed)",
                        subtitle: "of \(goalStats.total)",
                        color: .green,
                        icon: "flag.fill"
                    )

                    StatCard(
                        title: "Streak",
                        value: "\(moodTracker.getMoodStreaks().currentStreak)",
                        subtitle: "days",
                        color: .orange,
                        icon: "flame.fill"
                    )
                }
            }
        }
    }
    private func calculateGoalStats() -> (
        total: Int, completed: Int, active: Int
    ) {
        let total = habits.count
        let completed = habits.filter { $0.status.rawValue == "completed" }
            .count
        let active = habits.filter { $0.status.rawValue == "active" }.count
        return (total, completed, active)
    }

    private func calculateMoodDistribution() -> [MoodType: Int] {
        let monthlyMoods = moodTracker.getMonthlyMoods(month: selectedDate)
        var distribution: [MoodType: Int] = [:]

        //        for (_, entry) in monthlyMoods {
        //            distribution[entry.mood, default: 0] += 1
        //        }

        return distribution
    }
    // MARK: - Goal Progress
    private var goalProgressSection: some View {
        GradientCardViewStyle {
            VStack(alignment: .leading, spacing: 16) {
                Text("Goal Progress")
                    .font(.title2)
                    .fontWeight(.bold)

                let activeGoals = habits.filter {
                    $0.status.rawValue == "active"
                }
                let completedGoals = habits.filter {
                    $0.status.rawValue == "completed"
                }

                // Active Goals Progress
                if !activeGoals.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Active Goals (\(activeGoals.count))")
                            .font(.headline)

                        ForEach(activeGoals.prefix(3)) { goal in
                            GoalProgressRow(habit: goal)
                        }

                        if activeGoals.count > 3 {
                            Text("+\(activeGoals.count - 3) more goals...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                // Completed Goals
                if !completedGoals.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Completed Goals (\(completedGoals.count))")
                            .font(.headline)
                            .padding(.top, 8)

                        ForEach(completedGoals.prefix(2)) { goal in
                            HStack {
                                Text(goal.name)
                                    .font(.subheadline)
                                Spacer()
                                Text("Completed")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }

                if activeGoals.isEmpty && completedGoals.isEmpty {
                    Text("No goals tracked yet")
                        .foregroundColor(.secondary)
                        .italic()
                }
            }
        }
    }
}
//
//    // MARK: - Mood Analysis
//    private var moodAnalysisSection: some View {
//        GradientCardViewStyle {
//
//            VStack(alignment: .leading, spacing: 16) {
//                Text("Mood Analysis")
//                    .font(.title2)
//                    .fontWeight(.bold)
//
//                let moodStats = moodTracker.getMonthlyMoodStats(
//                    month: selectedDate
//                )
//                let moodDistribution = calculateMoodDistribution()
//
//                // Mood Distribution Chart
//                VStack(alignment: .leading) {
//                    Text("Mood Distribution")
//                        .font(.headline)
//
//                    ForEach(
//                        moodDistribution.sorted(by: { $0.value > $1.value }),
//                        id: \.key
//                    ) { mood, count in
//                        if count > 0 {
//                            HStack {
//                                Text(mood.emoji)
//                                    .font(.title3)
//                                Text(mood.name)
//                                    .font(.subheadline)
//                                    .frame(width: 80, alignment: .leading)
//
//                                ProgressView(
//                                    value: Double(count),
//                                    total: Double(moodStats.total)
//                                )
//                                .progressViewStyle(LinearProgressViewStyle())
//                                .tint(mood.color)
//
//                                Text("\(count)")
//                                    .font(.caption)
//                                    .foregroundColor(.secondary)
//                            }
//                        }
//                    }
//                }
//
//                // Mood Trends
//                if let trend = calculateMoodTrend() {
//                    HStack {
//                        Image(
//                            systemName: trend.isImproving
//                                ? "arrow.up" : "arrow.down"
//                        )
//                        .foregroundColor(trend.isImproving ? .green : .red)
//                        Text(
//                            "Mood is \(trend.isImproving ? "improving" : "declining")"
//                        )
//                        Spacer()
//                        Text(String(format: "%.1f%%", trend.percentage))
//                            .foregroundColor(trend.isImproving ? .green : .red)
//                    }
//                    .padding()
//                    .background(
//                        trend.isImproving
//                            ? Color.green.opacity(0.1) : Color.red.opacity(0.1)
//                    )
//                    .cornerRadius(8)
//                }
//            }
//        }
//    }
//

//
//    // MARK: - Mood-Goal Correlation
//    private var moodGoalCorrelationSection: some View {
//        GradientCardViewStyle {
//            VStack(alignment: .leading, spacing: 16) {
//                Text("Mood & Goal Correlation")
//                    .font(.title2)
//                    .fontWeight(.bold)
//
//                let correlation = calculateMoodGoalCorrelation()
//
//                if correlation.hasData {
//                    VStack(alignment: .leading, spacing: 12) {
//                        Text("Productivity Impact")
//                            .font(.headline)
//
//                        HStack {
//                            VStack {
//                                Text("\(correlation.productiveDays)")
//                                    .font(.title2)
//                                    .fontWeight(.bold)
//                                    .foregroundColor(.green)
//                                Text("Productive Days")
//                                    .font(.caption)
//                                    .foregroundColor(.secondary)
//                            }
//                            .frame(maxWidth: .infinity)
//
//                            VStack {
//                                Text("\(correlation.nonProductiveDays)")
//                                    .font(.title2)
//                                    .fontWeight(.bold)
//                                    .foregroundColor(.red)
//                                Text("Low Energy Days")
//                                    .font(.caption)
//                                    .foregroundColor(.secondary)
//                            }
//                            .frame(maxWidth: .infinity)
//                        }
//
//                        if correlation.averageMood > 0 {
//                            Text(
//                                "Average mood on productive days: \(String(format: "%.1f", correlation.averageMood))/10"
//                            )
//                            .font(.subheadline)
//                        }
//                    }
//                } else {
//                    Text("Not enough data for correlation analysis")
//                        .foregroundColor(.secondary)
//                        .italic()
//                }
//            }
//        }
//    }
//
//    // MARK: - Insights
//    private var insightsSection: some View {
//        GradientCardViewStyle {
//            VStack(alignment: .leading, spacing: 16) {
//                Text("Insights & Recommendations")
//                    .font(.title2)
//                    .fontWeight(.bold)
//
//                let insights = generateInsights()
//
//                ForEach(insights, id: \.self) { insight in
//                    HStack(alignment: .top) {
//                        Image(systemName: "lightbulb.fill")
//                            .foregroundColor(.yellow)
//                            .font(.subheadline)
//                        Text(insight)
//                            .font(.subheadline)
//                        Spacer()
//                    }
//                    .padding()
//                    .background(Color.yellow.opacity(0.1))
//                    .cornerRadius(8)
//                }
//            }
//        }
//    }
//
//    // MARK: - Helper Functions
//    private func calculateGoalStats() -> (
//        total: Int, completed: Int, active: Int
//    ) {
//        let total = goals.count
//        let completed = goals.filter { !$0.isActive }.count
//        let active = goals.filter { $0.isActive }.count
//        return (total, completed, active)
//    }
//
//    private func calculateMoodDistribution() -> [MoodType: Int] {
//        let monthlyMoods = moodTracker.getMonthlyMoods(month: selectedDate)
//        var distribution: [MoodType: Int] = [:]
//
//        for (_, entry) in monthlyMoods {
//            distribution[entry.mood, default: 0] += 1
//        }
//
//        return distribution
//    }
//
//    private func calculateMoodTrend() -> (
//        isImproving: Bool, percentage: Double
//    )? {
//        // Simplified trend calculation
//        let currentMonthStats = moodTracker.getMonthlyMoodStats(
//            month: selectedDate
//        )
//        let previousMonth = Calendar.current.date(
//            byAdding: .month,
//            value: -1,
//            to: selectedDate
//        )!
//        let previousMonthStats = moodTracker.getMonthlyMoodStats(
//            month: previousMonth
//        )
//
//        guard currentMonthStats.total > 0 && previousMonthStats.total > 0 else {
//            return nil
//        }
//
//        let currentPositiveRatio =
//            Double(currentMonthStats.positive) / Double(currentMonthStats.total)
//        let previousPositiveRatio =
//            Double(previousMonthStats.positive)
//            / Double(previousMonthStats.total)
//
//        let change =
//            ((currentPositiveRatio - previousPositiveRatio)
//                / previousPositiveRatio) * 100
//        return (change > 0, abs(change))
//    }
//
//    private func calculateMoodGoalCorrelation() -> (
//        hasData: Bool, productiveDays: Int, nonProductiveDays: Int,
//        averageMood: Double
//    ) {
//        // Simplified correlation analysis
//        let monthlyMoods = moodTracker.getMonthlyMoodCalendar(
//            month: selectedDate
//        )
//        var productiveDays = 0
//        var nonProductiveDays = 0
//        var totalMoodScore = 0.0
//        var count = 0
//
//        for day in monthlyMoods {
//            if let mood = day.mood {
//                let moodScore: Double
//                switch mood.category {
//                case .positive: moodScore = 8.0
//                case .neutral: moodScore = 5.0
//                case .negative: moodScore = 2.0
//                }
//
//                if moodScore >= 5.0 {
//                    productiveDays += 1
//                } else {
//                    nonProductiveDays += 1
//                }
//
//                totalMoodScore += moodScore
//                count += 1
//            }
//        }
//
//        let averageMood = count > 0 ? totalMoodScore / Double(count) : 0
//        return (count > 0, productiveDays, nonProductiveDays, averageMood)
//    }
//
//    private func generateInsights() -> [String] {
//        var insights: [String] = []
//        let moodStats = moodTracker.getMonthlyMoodStats(month: selectedDate)
//        let goalStats = calculateGoalStats()
//
//        if moodStats.positive >= moodStats.negative * 2 {
//            insights.append(
//                "You're maintaining a positive outlook! This is great for productivity."
//            )
//        }
//
//        if goalStats.active > 0 && goalStats.completed == 0 {
//            insights.append(
//                "Consider breaking down larger goals into smaller, achievable tasks."
//            )
//        }
//
//        if moodStats.negative > moodStats.positive {
//            insights.append(
//                "You've had some challenging days. Remember to practice self-care."
//            )
//        }
//
//        if insights.isEmpty {
//            insights.append(
//                "Keep tracking your mood and goals to unlock personalized insights!"
//            )
//        }
//
//        return insights
//    }
//}
//
//// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    let icon: String

    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}
//
struct GoalProgressRow: View {
    let habit: Habit

    var body: some View {
        PrimaryCardStyle {

            VStack(alignment: .leading) {
                HStack {
                    Text(habit.name)
                        .font(.subheadline)
                    Spacer()
                    Text(
                        "\(  habit.totalAttempts)"
                        //                        "\(habit.totalTasks - habit.remaining)/\(habit.totalTasks)"
                    )
                    .font(.caption)
                    .foregroundColor(.secondary)
                }

                //                ProgressView(value: habit.progress)
                //                    .progressViewStyle(LinearProgressViewStyle())
                //                    .tint(habit.progress > 0.7 ? .green : .blue)
                //
                //                Text("\(Int(habit.progress * 100))% complete")
                //                    .font(.caption2)
                //                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
    }
}
//
//// MARK: - Usage
////struct ReportView_Previews: PreviewProvider {
////    static var previews: some View {
////        ReportView(goals: sampleGoals)
////            .environmentObject({
////                let tracker = MoodTracker()
////                tracker.entries = sampleMoodEntries
////                return tracker
////            }())
////    }
////}
struct AnalyticsDashboard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(MoodTracker.self) private var moodTracker
    @Query private var moods: [Mood]
    @Query private var habits: [Habit]
    //    let goals: [SampleGoal] = sampleGoals

    @State private var selectedTimeFrame: TimeFrame = .week
    @State private var selectedPeriod: Date = Date()

    enum TimeFrame: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case quarter = "Quarter"
        //        case sixMonths = "6 Months"
        case year = "Year"
    }

    var body: some View {
        ZStack {
            Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 24) {
                    PrimaryCardStyle {

                        // Time Frame Picker
                        Picker("Time Frame", selection: $selectedTimeFrame) {
                            ForEach(TimeFrame.allCases, id: \.self) {
                                timeFrame in
                                Text(timeFrame.rawValue).tag(timeFrame)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.horizontal)

                        // Key Metrics
                        keyMetricsSection
                    }
                    // Habit Completion Bar Chart (Weekly)
                    if selectedTimeFrame == .week {
                        weeklyHabitCompletionChart
                    }

                    //                    // Completion Rate Line Charts
                    //                    completionRateLineCharts
                    //
                    //                    // Mood Line Charts
                    //                    moodLineCharts

                    // Detailed Statistics
                    detailedStatsSection
                }
                .padding()
            }
            .navigationTitle("Analytics Dashboard")
        }
    }

    // MARK: - Key Metrics
    private var keyMetricsSection: some View {
        GradientCardViewStyle {
            VStack(alignment: .leading, spacing: 16) {
                Text("Key Metrics")
                    .font(.title2)
                    .fontWeight(.bold)

                let completionRate = calculateOverallCompletionRate()
                let perfectDays = calculatePerfectDays()
                let streaks = moodTracker.getMoodStreaks()

                VStack(spacing: 12) {
                    MetricCard(
                        title: "Completion Rate",
                        value: "\(Int(completionRate * 100))%",
                        subtitle: "Habit completion",
                        color: .blue,
                        icon: "checkmark.circle.fill"
                    )

                    MetricCard(
                        title: "Perfect Days",
                        value: "\(perfectDays)",
                        subtitle: "All habits completed",
                        color: .green,
                        icon: "star.fill"
                    )

                    MetricCard(
                        title: "Current Streak",
                        value: "\(streaks.currentStreak)",
                        subtitle: "Consecutive days",
                        color: .orange,
                        icon: "flame.fill"
                    )
                }
            }
        }
    }

    // MARK: - Weekly Habit Completion Bar Chart
    private var weeklyHabitCompletionChart: some View {
        GradientCardViewStyle {
            VStack(alignment: .leading, spacing: 16) {
                Text("Daily Completion This Week")
                    .font(.title2)
                    .fontWeight(.bold)

                let weeklyData = getWeeklyHabitCompletion()

                if weeklyData.isEmpty {
                    Text("No data available for this week")
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(weeklyData) { dayData in
                            VStack {
                                Text("\(Int(dayData.completionRate * 100))%")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)

                                let barHeight = max(
                                    10,
                                    min(100, dayData.completionRate * 100)
                                )  // Ensure min/max height
                                Rectangle()
                                    .fill(
                                        getColorForCompletionRate(
                                            dayData.completionRate
                                        )
                                    )
                                    .frame(width: 20, height: barHeight)
                                    .cornerRadius(4)

                                Text(dayData.dayName.prefix(1))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 150)
                    .padding()

                    let average =
                        weeklyData.map { $0.completionRate }.reduce(0, +)
                        / Double(weeklyData.count)
                    Text("Average: \(Int(average * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    private func getColorForCompletionRate(_ rate: Double) -> Color {
        switch rate {
        case 0.8...1.0: return .green
        case 0.5..<0.8: return .orange
        default: return .red
        }
    }
    //    // MARK: - Completion Rate Line Charts
    //    private var completionRateLineCharts: some View {
    //        GradientCardViewStyle{
    //            VStack(alignment: .leading, spacing: 16) {
    //                Text("Completion Rate Trends")
    //                    .font(.title2)
    //                    .fontWeight(.bold)
    //
    //                TabView {
    //                    completionRateChart(for: .quarter, title: "Quarterly Trend")
    //                        .padding()
    //
    //                    completionRateChart(for: .sixMonths, title: "6-Month Trend")
    //                        .padding()
    //
    //                    completionRateChart(for: .year, title: "Yearly Trend")
    //                        .padding()
    //                }
    //                .tabViewStyle(PageTabViewStyle())
    //                .frame(height: 300)
    //            }
    //            .padding()
    //        }
    //    }
    // MARK: - Mood Line Charts
    //    private var moodLineCharts: some View {
    //        GradientCardViewStyle{
    //            VStack(alignment: .leading, spacing: 16) {
    //                Text("Mood Trends")
    //                    .font(.title2)
    //                    .fontWeight(.bold)
    //
    //                TabView {
    //                    moodChart(for: .week, title: "Weekly Mood")
    //                        .padding()
    //
    //                    moodChart(for: .month, title: "Monthly Mood")
    //                        .padding()
    //
    //                    moodChart(for: .quarter, title: "Quarterly Mood")
    //                        .padding()
    //
    //                    moodChart(for: .sixMonths, title: "6-Month Mood")
    //                        .padding()
    //                }
    //                .tabViewStyle(PageTabViewStyle())
    //                .frame(height: 300)
    //            }
    //            .padding()
    //        }
    //    }
    // MARK: - Detailed Statistics
    private var detailedStatsSection: some View {
        GradientCardViewStyle {
            VStack(alignment: .leading, spacing: 16) {
                Text("Detailed Statistics")
                    .font(.title2)
                    .fontWeight(.bold)

                let stats = calculateDetailedStats()

                Grid(
                    alignment: .leading,
                    horizontalSpacing: 20,
                    verticalSpacing: 12
                ) {
                    GridRow {
                        Text("Total Habits Tracked:")
                            .font(.subheadline)
                        Text("\(stats.totalHabits)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }

                    GridRow {
                        Text("Average Daily Completion:")
                            .font(.subheadline)
                        Text("\(Int(stats.avgDailyCompletion * 100))%")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(
                                stats.avgDailyCompletion > 0.7
                                    ? .green : .orange
                            )
                    }

                    GridRow {
                        Text("Best Completion Day:")
                            .font(.subheadline)
                        Text(
                            "\(stats.bestDay), \(Int(stats.bestDayRate * 100))%"
                        )
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                    }

                    GridRow {
                        Text("Consistency Score:")
                            .font(.subheadline)
                        Text("\(Int(stats.consistency * 100))%")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(
                                stats.consistency > 0.8 ? .green : .orange
                            )
                    }
                }
            }
            .padding()
        }
    }

    // MARK: - Helper Functions
    private func calculateOverallCompletionRate() -> Double {

        let activeGoals = habits.filter { $0.status.rawValue == "active" }
        let completedGoals = habits.filter { $0.status.rawValue == "completed" }

        guard !activeGoals.isEmpty else { return 0 }
        let completedHabitsCount = completedGoals.reduce(0) {
            $0 + $1.completions.count
        }
        let activatedHabitsCount = completedGoals.reduce(0) {
            $0 + $1.activations.count
        }
        let skippedHabitsCount = completedGoals.reduce(0) {
            $0 + $1.skipping.count
        }
        let remindersHabitsCount = completedGoals.reduce(0) {
            $0 + $1.reminders.count
        }

        let totalHabits =
            activatedHabitsCount + skippedHabitsCount + completedHabitsCount
            + remindersHabitsCount
        //        let totalTasks = activeGoals.reduce(0) { $0 + $1.totalTasks }
        //        let completedTasks = activeGoals.reduce(0) {
        //            $0 + ($1.totalTasks - $1.remaining)
        //        }

        return totalHabits > 0
            ? Double(completedHabitsCount) / Double(totalHabits) : 0
    }

    private func calculatePerfectDays() -> Int {
        let calendar = Calendar.current
        let last30Days = calendar.date(byAdding: .day, value: -30, to: Date())!
        var perfectDays = 0

        for dayOffset in 0..<30 {
            guard
                let date = calendar.date(
                    byAdding: .day,
                    value: -dayOffset,
                    to: Date()
                )
            else { continue }

            let dailyCompletion = calculateDailyCompletionRate(for: date)
            if dailyCompletion >= 0.95 {  // 95% or higher considered "perfect"
                perfectDays += 1
            }
        }

        return perfectDays
    }

    private func calculateDailyCompletionRate(for date: Date) -> Double {

        let activeGoals = habits.filter { $0.status.rawValue == "active" }
        let completedGoals = habits.filter { $0.status.rawValue == "completed" }

        guard !activeGoals.isEmpty else { return 0 }

        // This is simplified - you'd need actual daily completion data
        return Double.random(in: 0.6...1.0)  // Placeholder
    }

    private func getWeeklyHabitCompletion() -> [DailyCompletion] {
        let calendar = Calendar.current
        let weekStart = Date().startOfWeek
        var weeklyData: [DailyCompletion] = []

        for dayOffset in 0..<7 {
            guard
                let date = calendar.date(
                    byAdding: .day,
                    value: dayOffset,
                    to: weekStart
                )
            else { continue }
            let completionRate = calculateDailyCompletionRate(for: date)
            let dayName = calendar.weekdaySymbols[
                calendar.component(.weekday, from: date) - 1
            ]

            weeklyData.append(
                DailyCompletion(
                    date: date,
                    dayName: dayName,
                    completionRate: completionRate
                )
            )
        }

        return weeklyData
    }

    //    private func completionRateChart(for timeFrame: TimeFrame, title: String)
    //        -> some View
    //    {
    //        GradientCardViewStyle{
    //            VStack {
    //                Text(title)
    //                    .font(.headline)
    //
    //                // Simplified chart - you'd use a proper charting library
    //                ZStack {
    //                    // Grid lines
    //                    ForEach(0..<5) { i in
    //                        HorizontalLine(y: CGFloat(i) * 50)
    //                            .stroke(
    //                                Color.gray.opacity(0.3),
    //                                style: StrokeStyle(lineWidth: 1, dash: [5])
    //                            )
    //                    }
    //
    //                    // Data line
    //                    Path { path in
    //                        let data = generateCompletionData(for: timeFrame)
    //                        for (index, value) in data.enumerated() {
    //                            let x = CGFloat(index) * 30
    //                            let y = CGFloat(200 - (value * 200))
    //                            if index == 0 {
    //                                path.move(to: CGPoint(x: x, y: y))
    //                            } else {
    //                                path.addLine(to: CGPoint(x: x, y: y))
    //                            }
    //                        }
    //                    }
    //                    .stroke(Color.blue, lineWidth: 2)
    //
    //                    // Data points
    //                    ForEach(
    //                        Array(generateCompletionData(for: timeFrame).enumerated()),
    //                        id: \.offset
    //                    ) { index, value in
    //                        Circle()
    //                            .fill(Color.blue)
    //                            .frame(width: 8, height: 8)
    //                            .position(
    //                                x: CGFloat(index) * 30,
    //                                y: CGFloat(200 - (value * 200))
    //                            )
    //                    }
    //                }
    //                .frame(height: 200)
    //                .padding()
    //            }
    //        }}

    //    private func moodChart(for timeFrame: TimeFrame, title: String) -> some View
    //    {
    //            VStack {
    //                Text(title)
    //                    .font(.headline)
    //
    //                // Simplified mood chart
    //                ZStack {
    //                    // Grid lines
    //                    ForEach(0..<5) { i in
    //                        HorizontalLine(y: CGFloat(i) * 50)
    //                            .stroke(
    //                                Color.gray.opacity(0.3),
    //                                style: StrokeStyle(lineWidth: 1, dash: [5])
    //                            )
    //                    }
    //
    //                    // Data line
    //                    Path { path in
    //                        let data = generateMoodData(for: timeFrame)
    //                        for (index, value) in data.enumerated() {
    //                            let x = CGFloat(index) * 30
    //                            let y = CGFloat(200 - (value * 40))  // Scale for mood scores 1-10
    //                            if index == 0 {
    //                                path.move(to: CGPoint(x: x, y: y))
    //                            } else {
    //                                path.addLine(to: CGPoint(x: x, y: y))
    //                            }
    //                        }
    //                    }
    //                    .stroke(Color.purple, lineWidth: 2)
    //                }
    //                .frame(height: 200)
    //                .padding()
    //            }
    //
    //    }

    //    private func generateCompletionData(for timeFrame: TimeFrame) -> [Double] {
    //        // Generate sample data - replace with real data
    //        switch timeFrame {
    //        case .quarter:
    //            return [
    //                0.6, 0.7, 0.75, 0.8, 0.85, 0.9, 0.88, 0.92, 0.95, 0.93, 0.96,
    //                0.98,
    //            ]
    //        case .sixMonths:
    //            return [
    //                0.5, 0.6, 0.65, 0.7, 0.75, 0.8, 0.82, 0.85, 0.88, 0.9, 0.92,
    //                0.94, 0.93, 0.95, 0.96,
    //            ]
    //        case .year:
    //            return [
    //                0.4, 0.5, 0.55, 0.6, 0.65, 0.7, 0.72, 0.75, 0.78, 0.8, 0.83,
    //                0.85, 0.87, 0.89, 0.91, 0.92, 0.93, 0.94,
    //            ]
    //        default: return []
    //        }
    //    }

    //    private func generateMoodData(for timeFrame: TimeFrame) -> [Double] {
    //        // Generate sample mood data (scale 1-10)
    //        switch timeFrame {
    //        case .week: return [6.5, 7.2, 6.8, 7.5, 8.2, 8.5, 7.8]
    //        case .month:
    //            return [
    //                6.0, 6.5, 7.0, 7.2, 7.5, 7.8, 8.0, 8.2, 8.0, 7.8, 7.5, 7.8, 8.0,
    //                8.2, 8.5, 8.3, 8.0, 7.8, 7.5, 7.8, 8.0, 8.2, 8.5, 8.7, 8.5, 8.3,
    //                8.0, 7.8, 8.0, 8.2,
    //            ]
    //        case .quarter:
    //            return [6.5, 6.8, 7.2, 7.5, 7.8, 8.0, 8.2, 8.0, 7.8, 7.5, 7.8, 8.0]
    //        case .sixMonths:
    //            return [
    //                6.0, 6.5, 7.0, 7.2, 7.5, 7.8, 8.0, 8.2, 8.0, 7.8, 7.5, 7.8, 8.0,
    //                8.2, 8.5, 8.3, 8.0, 7.8, 7.5, 7.8, 8.0, 8.2, 8.5, 8.7, 8.5, 8.3,
    //            ]
    //        default: return []
    //        }
    //    }

    private func calculateDetailedStats() -> (
        totalHabits: Int, avgDailyCompletion: Double, bestDay: String,
        bestDayRate: Double, consistency: Double
    ) {
        let totalHabits = habits.count
        let avgDailyCompletion = 0.82  // Placeholder
        let bestDay = "Wednesday"
        let bestDayRate = 0.95
        let consistency = 0.78

        return (
            totalHabits, avgDailyCompletion, bestDay, bestDayRate, consistency
        )
    }
}

// MARK: - Supporting Models and Views
struct DailyCompletion: Identifiable {
    let id = UUID()
    let date: Date
    let dayName: String
    let completionRate: Double
}

struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
            }
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct HorizontalLine: Shape {
    let y: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: y))
        path.addLine(to: CGPoint(x: rect.width, y: y))
        return path
    }
}
