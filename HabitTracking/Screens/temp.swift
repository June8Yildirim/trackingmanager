// //
// //  ReportView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2025-12-31.
// //

// import SwiftUI
// import SwiftData
// import Charts

// struct ReportView: View {
//     @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
//     @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
//     @Environment(\.colorScheme) private var colorScheme
    
//     @State private var selectedPeriod: TimePeriod = .week
//     @State private var selectedHabit: Habit?
    
//     // Cached computed values to avoid recalculating on every render
//     @State private var cachedCompletionStats: (completed: Int, total: Int) = (0, 0)
//     @State private var cachedAverageMood: Double? = nil
//     @State private var cacheKey: String = ""
//     @State private var hasInitialized: Bool = false
    
//     private var activeHabits: [Habit] {
//         habits.filter { $0.status == .active }
//     }
    
//     private var completionStats: (completed: Int, total: Int) {
//         cachedCompletionStats
//     }
    
//     private var averageMood: Double? {
//         cachedAverageMood
//     }
    
//     private func refreshCache() {
//         let newCacheKey = "\(selectedPeriod.rawValue)-\(activeHabits.count)-\(moods.count)"
//         guard newCacheKey != cacheKey || !hasInitialized else {
//             return
//         }
        
//         let result = updateCachedStats(
//             selectedPeriod: selectedPeriod,
//             activeHabits: activeHabits,
//             moods: moods
//         )
//         cachedCompletionStats = result.stats
//         cachedAverageMood = result.averageMood
//         cacheKey = result.cacheKey
//         hasInitialized = true
        
//         // Debug output
//         #if DEBUG
//         print("🔄 Cache refreshed: \(activeHabits.count) habits, \(moods.count) moods")
//         print("   Stats: \(result.stats.completed)/\(result.stats.total)")
//         #endif
//     }
    
//     var body: some View {
//         NavigationStack {
//             ScrollView {
//                 VStack(spacing: 20) {
//                     // Period selector
//                     Picker("Period", selection: $selectedPeriod) {
//                         ForEach(TimePeriod.allCases, id: \.self) { period in
//                             Text(period.rawValue).tag(period)
//                         }
//                     }
//                     .pickerStyle(.segmented)
//                     .padding(.horizontal)
//                     .padding(.top, 8)
//                     .onChange(of: selectedPeriod) {
//                         refreshCache()
//                     }
//                     .onChange(of: habits) { oldValue, newValue in
//                         // Refresh when habits array changes
//                         if oldValue.count != newValue.count {
//                             refreshCache()
//                         }
//                     }
//                     .onChange(of: moods) { oldValue, newValue in
//                         // Refresh when moods array changes
//                         if oldValue.count != newValue.count {
//                             refreshCache()
//                         }
//                     }
//                     .onAppear {
//                         // Always refresh on appear to ensure data is loaded
//                         refreshCache()
//                     }
//                     .task(id: activeHabits.count) {
//                         // Refresh when active habits count changes
//                         refreshCache()
//                     }
//                     .task(id: moods.count) {
//                         // Refresh when moods count changes
//                         refreshCache()
//                     }
                    
//                     if !activeHabits.isEmpty || !moods.isEmpty {
//     //                    CompletionGridView(completionStats: completionStats, averageMood: averageMood, activeHabits: activeHabits)
//                         HeatmapView(selectedPeriod: selectedPeriod, activeHabits: activeHabits, colorScheme: colorScheme)
//                         ChartsView(activeHabits: activeHabits, moods: moods, selectedPeriod: selectedPeriod)
//                     } else {
//                         // Empty state
//                         VStack(spacing: 16) {
//                             Image(systemName: "chart.bar.xaxis")
//                                 .font(.system(size: 64))
//                                 .foregroundColor(Color.textSecondary(for: colorScheme))
//                             Text("No Data Available")
//                                 .font(.title2)
//                                 .fontWeight(.semibold)
//                                 .foregroundColor(Color.textPrimary(for: colorScheme))
//                             Text("Start tracking habits to see your reports here")
//                                 .font(.subheadline)
//                                 .foregroundColor(Color.textSecondary(for: colorScheme))
//                                 .multilineTextAlignment(.center)
//                         }
//                         .padding(.top, 60)
//                     }
                    
                   
//                 }
//             }
//             .navigationTitle("Reports")
//             .background(Color.backgroundPrimary(for: colorScheme))
//         }
//     }
    
// }


// #Preview {
//     ReportView()
//         .modelContainer(ModelContainer.previewContainer())
// }



//
//  ReportView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

// import SwiftUI
// import SwiftData
// import Charts

// struct ReportView: View {
//     @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
//     @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
//     @Environment(\.colorScheme) private var colorScheme
    
//     @State private var selectedPeriod: TimePeriod = .week
//     @State private var selectedHabit: Habit?

    
//     private var activeHabits: [Habit] {
//         habits.filter { $0.status == .active }
//     }
    
//     private var completionStats: (completed: Int, total: Int) {
//         let period = getPeriodDates(for: selectedPeriod)
//         let relevantHabits = activeHabits.filter { habit in
//             habit.startDate <= period.end &&
//             (habit.endDate == nil || habit.endDate! >= period.start)
//         }
        
//         var completed = 0
//         var total = 0
        
//         for habit in relevantHabits {
//             let expectedCompletions = habit.getExpectedCompletions(for: period)
//             let actualCompletions = habit.completions.filter { completion in
//                 period.contains(completion.date) && completion.status == .completed
//             }.count
            
//             total += expectedCompletions
//             completed += actualCompletions
//         }
        
//         return (completed, total)
//     }
    
//     private var averageMood: Double? {
//         guard !moods.isEmpty else { return nil }
//         let period = getPeriodDates(for: selectedPeriod)
//         let relevantMoods = moods.filter { period.contains($0.moodDate) }
        
//         guard !relevantMoods.isEmpty else { return nil }
        
//         let moodValues = relevantMoods.map { mood -> Int in
//             switch mood.moodType {
//             case .verySad: return 1
//             case .sad: return 2
//             case .neutral: return 3
//             case .happy: return 4
//             case .veryHappy: return 5
//             }
//         }
        
//         return Double(moodValues.reduce(0, +)) / Double(moodValues.count)
//     }
    
//     var body: some View {
//         NavigationStack {
//             ScrollView {
//                 VStack(spacing: 20) {
//                     // Period selector
//                     Picker("Period", selection: $selectedPeriod) {
//                         ForEach(TimePeriod.allCases, id: \.self) { period in
//                             Text(period.rawValue).tag(period)
//                         }
//                     }
//                     .pickerStyle(.segmented)
//                     .padding(.horizontal)
//                     .padding(.top, 8)
                    
//                     // Repository-style grid layout
//                     LazyVGrid(columns: [
//                         GridItem(.flexible(), spacing: 16),
//                         GridItem(.flexible(), spacing: 16)
//                     ], spacing: 16) {
//                         // Completion Rate Card
//                         StatCard(
//                             title: "Completion",
//                             icon: "checkmark.circle.fill",
//                             iconColor: .green,
//                             value: {
//                                 let stats = completionStats
//                                 let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
//                                 return "\(Int(rate * 100))%"
//                             }(),
//                             subtitle: {
//                                 let stats = completionStats
//                                 return "\(stats.completed)/\(stats.total)"
//                             }(),
//                             colorScheme: colorScheme
//                         )
                        
//                         // Average Mood Card
//                         if let avgMood = averageMood {
//                             StatCard(
//                                 title: "Mood",
//                                 icon: "heart.fill",
//                                 iconColor: .pink,
//                                 value: String(format: "%.1f", avgMood),
//                                 subtitle: getMoodDescription(for: avgMood),
//                                 colorScheme: colorScheme,
//                                 emoji: getMoodEmoji(for: avgMood)
//                             )
//                         }
                        
//                         // Total Habits Card
//                         StatCard(
//                             title: "Active Habits",
//                             icon: "list.bullet",
//                             iconColor: .blue,
//                             value: "\(activeHabits.count)",
//                             subtitle: "Currently tracking",
//                             colorScheme: colorScheme
//                         )
                        
//                         // Total Streaks Card
//                         let totalStreaks = activeHabits.reduce(0) { $0 + $1.currentStreak }
//                         StatCard(
//                             title: "Total Streaks",
//                             icon: "flame.fill",
//                             iconColor: .orange,
//                             value: "\(totalStreaks)",
//                             subtitle: "Combined days",
//                             colorScheme: colorScheme
//                         )
                        
//                         // Longest Streak Card
//                         if let longestStreak = activeHabits.map({ $0.longestStreak }).max(), longestStreak > 0 {
//                             StatCard(
//                                 title: "Best Streak",
//                                 icon: "star.fill",
//                                 iconColor: .yellow,
//                                 value: "\(longestStreak)",
//                                 subtitle: "Days in a row",
//                                 colorScheme: colorScheme
//                             )
//                         }
                        
//                         // Completion Rate Card
//                         let stats = completionStats
//                         let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
//                         StatCard(
//                             title: "Success Rate",
//                             icon: "chart.bar.fill",
//                             iconColor: rate >= 0.8 ? .green : rate >= 0.5 ? .orange : .red,
//                             value: "\(Int(rate * 100))%",
//                             subtitle: "This period",
//                             colorScheme: colorScheme
//                         )
//                     }
//                     .padding(.horizontal)
                    
//                     // Habit Completion Cards - Repository Style (Monthly/Yearly)
//                     if selectedPeriod == .month || selectedPeriod == .year {
//                         VStack(alignment: .leading, spacing: 16) {
//                             HStack {
//                                 Text("Habit Completions")
//                                     .font(.title2)
//                                     .fontWeight(.bold)
//                                 Spacer()
//                             }
//                             .padding(.horizontal)
                            
//                             // Repository-style 2-column grid view
//                             LazyVGrid(columns: [
//                                 GridItem(.flexible(), spacing: 12),
//                                 GridItem(.flexible(), spacing: 12)
//                             ], spacing: 12) {
//                                 ForEach(activeHabits.sorted(by: { habit1, habit2 in
//                                     let stats1 = getCompletionStats(for: habit1)
//                                     let stats2 = getCompletionStats(for: habit2)
//                                     return stats1.completed > stats2.completed
//                                 })) { habit in
//                                     RepositoryHabitCard(
//                                         habit: habit,
//                                         period: selectedPeriod,
//                                         colorScheme: colorScheme
//                                     )
//                                 }
//                             }
//                             .padding(.horizontal)
//                         }
//                         .padding(.vertical)
//                     } else {
//                         // Top Streaks Section - Repository Style (Weekly)
//                         if !activeHabits.isEmpty {
//                             VStack(alignment: .leading, spacing: 12) {
//                                 HStack {
//                                     Text("Top Streaks")
//                                         .font(.title2)
//                                         .fontWeight(.bold)
//                                     Spacer()
//                                 }
//                                 .padding(.horizontal)
                                
//                                 ForEach(Array(activeHabits.sorted(by: { $0.currentStreak > $1.currentStreak }).prefix(5).enumerated()), id: \.element.id) { index, habit in
//                                     StreakRepositoryCard(
//                                         habit: habit,
//                                         rank: index + 1,
//                                         colorScheme: colorScheme
//                                     )
//                                     .padding(.horizontal)
//                                 }
//                             }
//                             .padding(.vertical)
//                         }
//                     }
                    
//                     // Heatmap Calendar
//                     if !activeHabits.isEmpty {
//                         HeatmapCalendarView(habits: activeHabits, period: selectedPeriod)
//                             .padding(.horizontal)
//                     }
                    
//                     // Charts Section - Repository Style
//                     VStack(spacing: 16) {
//                         // Habit Completion Chart Card
//                         if !activeHabits.isEmpty {
//                             RepositoryChartCard(
//                                 title: "Completion Trends",
//                                 icon: "chart.line.uptrend.xyaxis",
//                                 colorScheme: colorScheme
//                             ) {
//                                 HabitCompletionChart(habits: activeHabits, period: selectedPeriod)
//                                     .frame(height: 200)
//                             }
//                         }
                        
//                         // Mood Trend Chart Card
//                         if !moods.isEmpty {
//                             RepositoryChartCard(
//                                 title: "Mood Trends",
//                                 icon: "heart.circle.fill",
//                                 colorScheme: colorScheme
//                             ) {
//                                 MoodTrendChart(moods: moods, period: selectedPeriod)
//                                     .frame(height: 200)
//                             }
//                         }
//                     }
//                     .padding(.horizontal)
//                     .padding(.bottom)
//                 }
//             }
//             .navigationTitle("Reports")
//             .background(Color.backgroundPrimary(for: colorScheme))
//         }
//     }
    
//     private func getPeriodDates(for period: TimePeriod) -> DateInterval {
//         let calendar = Calendar.current
//         let now = Date()
        
//         switch period {
//         case .week:
//             return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
//         case .month:
//             return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//         case .year:
//             return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
//         }
//     }
    
//     private func getMoodEmoji(for value: Double) -> String {
//         switch value {
//         case 4.5...5.0: return "😄"
//         case 3.5..<4.5: return "😊"
//         case 2.5..<3.5: return "😐"
//         case 1.5..<2.5: return "😔"
//         default: return "😢"
//         }
//     }
    
//     private func getMoodDescription(for value: Double) -> String {
//         switch value {
//         case 4.5...5.0: return "Very Happy"
//         case 3.5..<4.5: return "Happy"
//         case 2.5..<3.5: return "Neutral"
//         case 1.5..<2.5: return "Sad"
//         default: return "Very Sad"
//         }
//     }
    
//     private func getCompletionStats(for habit: Habit) -> (completed: Int, expected: Int, rate: Double) {
//         let period = getPeriodDates(for: selectedPeriod)
//         let expected = habit.getExpectedCompletions(for: period)
//         let completed = habit.completions.filter { completion in
//             period.contains(completion.date) && completion.status == .completed
//         }.count
        
//         let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        
//         return (completed, expected, rate)
//     }
// }

// MARK: - Repository Style Card Components
//
//struct StatCard: View {
//    let title: String
//    let icon: String
//    let iconColor: Color
//    let value: String
//    let subtitle: String
//    let colorScheme: ColorScheme
//    var emoji: String? = nil
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Image(systemName: icon)
//                    .foregroundColor(iconColor)
//                    .font(.title3)
//                Spacer()
//                if let emoji = emoji {
//                    Text(emoji)
//                        .font(.title2)
//                }
//            }
//            
//            VStack(alignment: .leading, spacing: 4) {
//                Text(value)
//                    .font(.system(size: 32, weight: .bold))
//                    .foregroundColor(Color.textPrimary(for: colorScheme))
//                
//                Text(title)
//                    .font(.subheadline)
//                    .foregroundColor(Color.textSecondary(for: colorScheme))
//                    .fontWeight(.medium)
//                
//                Text(subtitle)
//                    .font(.caption)
//                    .foregroundColor(Color.textSecondary(for: colorScheme))
//            }
//        }
//        .padding()
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(
//            RoundedRectangle(cornerRadius: 16)
//                .fill(Color.backgroundSecondary(for: colorScheme))
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 16)
//                .stroke(Color.border(for: colorScheme), lineWidth: 1)
//        )
//        .shadow(color: Color.shadow(for: colorScheme), radius: 8, x: 0, y: 2)
//    }
//}

//struct RepositoryHabitCard: View {
//    let habit: Habit
//    let period: ReportView.TimePeriod
//    let colorScheme: ColorScheme
//    
//    private var periodInterval: DateInterval {
//        let calendar = Calendar.current
//        let now = Date()
//        
//        switch period {
//        case .month:
//            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//        case .year:
//            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
//        default:
//            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//        }
//    }
//    
//    private var completionStats: (completed: Int, expected: Int, rate: Double) {
//        let period = periodInterval
//        let expected = habit.getExpectedCompletions(for: period)
//        let completed = habit.completions.filter { completion in
//            period.contains(completion.date) && completion.status == .completed
//        }.count
//        
//        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
//        
//        return (completed, expected, rate)
//    }
//    
//    private var completionGrid: [Bool] {
//        let calendar = Calendar.current
//        
//        if period == .month {
//            // For monthly view, show last 30 days
//            var grid: [Bool] = []
//            let now = Date()
//            
//            for dayOffset in -29...0 {
//                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
//                    let dayStart = calendar.startOfDay(for: date)
//                    let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
//                    
//                    let isCompleted = habit.completions.contains { completion in
//                        completion.status == .completed &&
//                        completion.date >= dayStart &&
//                        completion.date < dayEnd
//                    }
//                    
//                    grid.append(isCompleted)
//                }
//            }
//            
//            return grid
//        } else if period == .year {
//            // For yearly view, show weeks
//            var grid: [Bool] = []
//            let now = Date()
//            let yearStart = calendar.dateInterval(of: .year, for: now)?.start ?? now
//            var currentDate = yearStart
//            
//            while currentDate <= now {
//                let weekEnd = calendar.date(byAdding: .day, value: 6, to: currentDate) ?? currentDate
//                let weekStart = calendar.startOfDay(for: currentDate)
//                let weekEndDate = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: weekEnd))!
//                
//                let hasCompletion = habit.completions.contains { completion in
//                    completion.status == .completed &&
//                    completion.date >= weekStart &&
//                    completion.date < weekEndDate
//                }
//                
//                grid.append(hasCompletion)
//                currentDate = calendar.date(byAdding: .day, value: 7, to: currentDate) ?? currentDate
//            }
//            
//            return grid
//        } else {
//            return []
//        }
//    }
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 1) {
//            // Header with icon and title
//            HStack(spacing: 2) {
//                Image(systemName: habit.icon)
//                    .foregroundColor(habit.swiftUIColor)
//                    .font(.title2)
//                    .frame(width: 32, height: 32)
//                
//                Text(habit.name)
//                    .font(.headline)
//                    .fontWeight(.semibold)
//                    .foregroundColor(Color.textPrimary(for: colorScheme))
//                
//                Spacer()
//            }
//            
//            // Stats row
//            HStack(spacing: 6) {
//                HStack(spacing: 6) {
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(.green)
//                        .font(.subheadline)
//                    Text("\(completionStats.completed)")
//                        .font(.subheadline)
//                        .fontWeight(.medium)
//                        .foregroundColor(Color.textPrimary(for: colorScheme))
//                }
//                
//                HStack(spacing: 6) {
//                    Image(systemName: "flame.fill")
//                        .foregroundColor(.orange)
//                        .font(.subheadline)
//                    Text("\(habit.currentStreak)")
//                        .font(.subheadline)
//                        .fontWeight(.medium)
//                        .foregroundColor(Color.textPrimary(for: colorScheme))
//                }
//                
//                Spacer()
//            }
//            
//            // Completion grid (like heatmap calendar)
//            let grid = completionGrid
//            let columns = period == .month ? 7 : (period == .year ? 26 : 7) // 7 columns for month (30 days), 26 for year (52 weeks in 2 rows)
//            
//            VStack(alignment: .leading, spacing: 6) {
//                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: columns), spacing: 4) {
//                    ForEach(0..<grid.count, id: \.self) { index in
//                        RoundedRectangle(cornerRadius: 3)
//                            .fill(grid[index] ? habit.swiftUIColor : Color.gray.opacity(colorScheme == .dark ? 0.3 : 0.2))
//                            .frame(width: 14, height: 14)
//                    }
//                }
//            }
//            
////            // Completion button
////            Button(action: {}) {
////                HStack {
////                    Image(systemName: "checkmark")
////                        .font(.headline)
////                    Text("Completed")
////                        .fontWeight(.semibold)
////                }
////                .frame(maxWidth: .infinity)
////                .padding(.vertical, 12)
////                .background(habit.swiftUIColor)
////                .foregroundColor(.white)
////                .cornerRadius(10)
////            }
////            .buttonStyle(PlainButtonStyle())
//        }
//        .padding()
//        .background(
//            RoundedRectangle(cornerRadius: 16)
//                .fill(Color.backgroundPrimary(for: colorScheme))
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 16)
//                .stroke(Color.backgroundTertiary(for: colorScheme), lineWidth: 1)
//        )
//    }
//}

//struct StreakRepositoryCard: View {
//    let habit: Habit
//    let rank: Int
//    let colorScheme: ColorScheme
//    
//    var body: some View {
//        HStack(spacing: 16) {
//            // Rank badge
//            ZStack {
//                Circle()
//                    .fill(habit.swiftUIColor.opacity(0.2))
//                    .frame(width: 40, height: 40)
//                
//                Text("\(rank)")
//                    .font(.headline)
//                    .fontWeight(.bold)
//                    .foregroundColor(habit.swiftUIColor)
//            }
//            
//            // Habit icon
//            ZStack {
//                Circle()
//                    .fill(habit.swiftUIColor.opacity(0.15))
//                    .frame(width: 50, height: 50)
//                
//                Image(systemName: habit.icon)
//                    .foregroundColor(habit.swiftUIColor)
//                    .font(.title3)
//            }
//            
//            // Habit info
//            VStack(alignment: .leading, spacing: 4) {
//                Text(habit.name)
//                    .font(.headline)
//                    .foregroundColor(Color.textPrimary(for: colorScheme))
//                
//                Text(habit.category.displayName)
//                    .font(.caption)
//                    .foregroundColor(Color.textSecondary(for: colorScheme))
//
//            }
//            
//            Spacer()
//            
//            // Streak info
//            VStack(alignment: .trailing, spacing: 4) {
//                HStack(spacing: 4) {
//                    Image(systemName: "flame.fill")
//                        .foregroundColor(.orange)
//                        .font(.caption)
//                    Text("\(habit.currentStreak)")
//                        .font(.headline)
//                        .fontWeight(.bold)
//                }
//                
//                Text("days")
//                    .font(.caption2)
//                    .foregroundColor(Color.textSecondary(for: colorScheme))
//            }
//        }
//        .padding()
//        .background(
//            RoundedRectangle(cornerRadius: 12)
//                .fill(Color.backgroundPrimary(for: colorScheme))
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 12)
//                .stroke(Color.backgroundTertiary(for: colorScheme).opacity(0.1), lineWidth: 1)
//        )
//        .shadow(color: Color.shadow(for: colorScheme), radius: 5, x: 0, y: 2)
//    }
//}

//struct RepositoryChartCard<Content: View>: View {
//    let title: String
//    let icon: String
//    let colorScheme: ColorScheme
//    @ViewBuilder let content: Content
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            HStack {
//                Image(systemName: icon)
//                    .foregroundColor(Color.blue)
//                    .font(.title3)
//                Text(title)
//                    .font(.headline)
//                    .fontWeight(.semibold)
//                Spacer()
//            }
//            
//            content
//        }
//        .padding()
//        .background(
//            RoundedRectangle(cornerRadius: 16)
//                .fill(Color.backgroundPrimary(for: colorScheme))
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 16)
//                .stroke(Color.backgroundTertiary(for: colorScheme), lineWidth: 1)
//        )
//        .shadow(color: Color.shadow(for: colorScheme), radius: 8, x: 0, y: 2)
//    }
//}

// MARK: - Chart Components

//struct HabitCompletionChart: View {
//    let habits: [Habit]
//    let period: ReportView.TimePeriod
//    
//    @Environment(\.colorScheme) private var colorScheme
//    private var chartData: [(day: Date, count: Int)] {
//        let calendar = Calendar.current
//        let periodInterval = getPeriodDates(for: period)
//        
//        var data: [(Date, Int)] = []
//        var currentDate = periodInterval.start
//        
//        while currentDate <= periodInterval.end {
//            let dayStart = calendar.startOfDay(for: currentDate)
//            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
//            
//            let count = habits.reduce(0) { total, habit in
//                let completions = habit.completions.filter { completion in
//                    completion.status == .completed &&
//                    completion.date >= dayStart &&
//                    completion.date < dayEnd
//                }.count
//                return total + completions
//            }
//            
//            data.append((dayStart, count))
//            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
//        }
//        
//        return data
//    }
//    
//    var body: some View {
//        if #available(iOS 16.0, *) {
//            Chart {
//                ForEach(chartData, id: \.day) { data in
//                    LineMark(
//                        x: .value("Day", data.day, unit: .day),
//                        y: .value("Completions", data.count)
//                    )
//                    .foregroundStyle(.blue)
//                    .interpolationMethod(.catmullRom)
//                    
//                    AreaMark(
//                        x: .value("Day", data.day, unit: .day),
//                        y: .value("Completions", data.count)
//                    )
//                    .foregroundStyle(
//                        LinearGradient(
//                            colors: [.blue.opacity(0.3), .blue.opacity(0.0)],
//                            startPoint: .top,
//                            endPoint: .bottom
//                        )
//                    )
//                    .interpolationMethod(.catmullRom)
//                }
//            }
//            .chartXAxis {
//                AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
//                    AxisGridLine()
//                    AxisValueLabel(format: .dateTime.month().day())
//                }
//            }
//        } else {
//            VStack {
//                Text("Chart requires iOS 16+")
//                    .foregroundColor(Color.textSecondary(for: colorScheme))
//            }
//        }
//    }
//    
//    private func getPeriodDates(for period: ReportView.TimePeriod) -> DateInterval {
//        let calendar = Calendar.current
//        let now = Date()
//        
//        switch period {
//        case .week:
//            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
//        case .month:
//            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//        case .year:
//            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
//        }
//    }
//}

//struct MoodTrendChart: View {
//    let moods: [Mood]
//    let period: ReportView.TimePeriod
//    
//    private var chartData: [(date: Date, value: Int)] {
//        let periodInterval = getPeriodDates(for: period)
//        
//        return moods.filter { periodInterval.contains($0.moodDate) }
//            .sorted { $0.moodDate < $1.moodDate }
//            .map { mood -> (Date, Int) in
//                let value: Int
//                switch mood.moodType {
//                case .verySad: value = 1
//                case .sad: value = 2
//                case .neutral: value = 3
//                case .happy: value = 4
//                case .veryHappy: value = 5
//                }
//                return (mood.moodDate, value)
//            }
//    }
//    
//    var body: some View {
//        if #available(iOS 16.0, *) {
//            Chart {
//                ForEach(chartData, id: \.date) { data in
//                    LineMark(
//                        x: .value("Date", data.date),
//                        y: .value("Mood", data.value)
//                    )
//                    .foregroundStyle(.pink)
//                    .interpolationMethod(.catmullRom)
//                    
//                    PointMark(
//                        x: .value("Date", data.date),
//                        y: .value("Mood", data.value)
//                    )
//                    .foregroundStyle(.pink)
//                }
//            }
//            .chartYAxis {
//                AxisMarks(position: .leading, values: [1, 2, 3, 4, 5]) { value in
//                    AxisGridLine()
//                    AxisValueLabel {
//                        if let intValue = value.as(Int.self) {
//                            Text(getMoodEmoji(for: intValue))
//                        }
//                    }
//                }
//            }
//            .chartXAxis {
//                AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
//                    AxisGridLine()
//                    AxisValueLabel(format: .dateTime.month().day())
//                }
//            }
//        } else {
//            VStack {
//                Text("Chart requires iOS 16+")
//                    .foregroundColor(.secondary)
//            }
//        }
//    }
//    
//    private func getMoodEmoji(for value: Int) -> String {
//        switch value {
//        case 5: return "😄"
//        case 4: return "😊"
//        case 3: return "😐"
//        case 2: return "😔"
//        default: return "😢"
//        }
//    }
//    
//    private func getPeriodDates(for period: ReportView.TimePeriod) -> DateInterval {
//        let calendar = Calendar.current
//        let now = Date()
//        
//        switch period {
//        case .week:
//            return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
//        case .month:
//            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//        case .year:
//            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
//        }
//    }
//}

// #Preview {
//     ReportView()
//         .modelContainer(ModelContainer.previewContainer())
// }
