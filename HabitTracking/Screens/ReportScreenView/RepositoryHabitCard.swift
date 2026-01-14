//
//  RepositoryHabitCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData

struct RepositoryHabitCard: View {
    let habit: Habit
    let period: ReportScreen.TimePeriod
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
        let newKey = "\(habit.id)-\(period.rawValue)-\((habit.completions ?? []).count)"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedStats
    }
    
    private var completionGrid: [Bool] {
        let newKey = "\(habit.id)-\(period.rawValue)-\((habit.completions ?? []).count)"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedGrid
    }
    
    private func updateCache() {
        let calendar = Calendar.current
        let period = periodInterval
        let expected = habit.getExpectedCompletions(for: period)
        let completed = (habit.completions ?? []).filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        cachedStats = (completed, expected, rate)
        
        // Optimize grid computation by pre-filtering completions
        let relevantCompletions = (habit.completions ?? []).filter { completion in
            completion.status == .completed
        }
        let completionDates = Set(relevantCompletions.map { calendar.startOfDay(for: $0.date) })
        
        print("🔍 RepositoryHabitCard.updateCache - \(habit.name):")
        print("  Period: \(self.period)")
        print("  Completed: \(completed), Expected: \(expected)")
        print("  Total completions in habit: \((habit.completions ?? []).count)")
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
        
        cacheKey = "\(habit.id)-\(self.period.rawValue)-\((habit.completions ?? []).count)"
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
