//
//  RepositoryHabitCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//
import SwiftUI

struct RepositoryHabitCard: View {
    let habit: Habit
    let period: TimePeriod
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
            period.contains(completion.date) && completion.status == .completed
        }
        let completionDates = Set(relevantCompletions.map { calendar.startOfDay(for: $0.date) })
        
        #if DEBUG
        print("📅 \(habit.name) - Period: \(period.start)...\(period.end)")
        print("   Completions: \(completed), Expected: \(expected)")
        print("   Completion dates count: \(completionDates.count)")
        #endif
        
        if self.period == .month {
            var grid: [Bool] = []
            let now = Date()
            var completedDays = 0
            
            for dayOffset in -29...0 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                    let dayStart = calendar.startOfDay(for: date)
                    let isCompleted = completionDates.contains(dayStart)
                    grid.append(isCompleted)
                    if isCompleted {
                        completedDays += 1
                    }
                }
            }
            cachedGrid = grid
            
            #if DEBUG
            print("   Month grid: \(completedDays)/30 days completed")
            #endif
        } else if self.period == .year {
            var grid: [Bool] = []
            let now = Date()
            let yearStart = calendar.dateInterval(of: .year, for: now)?.start ?? now
            var currentDate = yearStart
            
            while currentDate <= now {
                let weekStart = calendar.startOfDay(for: currentDate)
                
                // Check if any completion exists in this week
                let hasCompletion = completionDates.contains { completionDate in
                    completionDate >= weekStart && completionDate < calendar.date(byAdding: .day, value: 7, to: weekStart)!
                }
                
                grid.append(hasCompletion)
                currentDate = calendar.date(byAdding: .day, value: 7, to: currentDate) ?? currentDate
            }
            cachedGrid = grid
        } else {
            cachedGrid = []
        }
        
        cacheKey = "\(habit.id)-\(self.period.rawValue)-\(habit.completions.count)"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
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
                    Text("\(completionStats.completed)")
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
            let grid = completionGrid
            let columns = period == .month ? 7 : (period == .year ? 26 : 7) // 7 columns for month (30 days), 26 for year (52 weeks in 2 rows)
            
            VStack(alignment: .leading, spacing: 6) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: columns), spacing: 4) {
                    ForEach(0..<grid.count, id: \.self) { index in
                        let isCompleted = grid[index]
                        RoundedRectangle(cornerRadius: 3)
                            .fill(isCompleted ? habit.swiftUIColor.opacity(0.9) : Color.gray.opacity(colorScheme == .dark ? 0.3 : 0.2))
                            .frame(width: 14, height: 14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3)
                                    .stroke(isCompleted ? habit.swiftUIColor.opacity(0.3) : Color.clear, lineWidth: 0.5)
                            )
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
