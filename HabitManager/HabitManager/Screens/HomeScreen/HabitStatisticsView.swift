//
//  HabitStatisticsView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Statistics View

struct HabitStatisticsView: View {
    let habit: Habit
    let timeframe: HabitDetailView.TimeFrame
    
    private var statsData: HabitStats {
        let calendar = Calendar.current
        let now = Date()
        let period: DateInterval
        
        switch timeframe {
        case .week:
            let start = now.startOfWeek()
            let end = now.endOfWeek()
            period = DateInterval(start: start, end: end)
        case .month:
            let start = now.startOfMonth()
            let end = now.endOfMonth()
            period = DateInterval(start: start, end: end)
        case .quarter:
            let start = calendar.date(byAdding: .month, value: -3, to: now) ?? now
            period = DateInterval(start: start, end: now)
        case .year:
            let start = calendar.date(byAdding: .year, value: -1, to: now) ?? now
            period = DateInterval(start: start, end: now)
        }
        
        return getStats(for: period)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Statistics")
                    .font(.headline)
                
                Spacer()
                
                Picker("Timeframe", selection: .constant(timeframe)) {
                    ForEach(HabitDetailView.TimeFrame.allCases, id: \.self) { frame in
                        Text(frame.rawValue).tag(frame)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                StatCardView(
                    title: "Completion Rate",
                    value: "\(Int(statsData.completionRate * 100))%",
                    icon: "chart.pie.fill",
                    color: .blue
                )
                
                StatCardView(
                    title: "Current Streak",
                    value: "\(habit.currentStreak)",
                    icon: "flame.fill",
                    color: .orange
                )
                
                StatCardView(
                    title: "Best Streak",
                    value: "\(habit.longestStreak)",
                    icon: "trophy.fill",
                    color: .yellow
                )
                
                StatCardView(
                    title: "Total Completions",
                    value: "\(statsData.totalCompletions)",
                    icon: "checkmark.circle.fill",
                    color: .green
                )
            }
        }
    }
    
    private func getStats(for period: DateInterval) -> HabitStats {
        let completions = habit.completions.filter { completion in
            period.contains(completion.date)
        }
        
        let completed = completions.filter { $0.status == .completed }.count
        let partial = completions.filter { $0.status == .partial }.count
        let missed = completions.filter { $0.status == .missed }.count
        let skipped = completions.filter { $0.status == .skipped }.count
        
        let totalValue = completions.reduce(0) { $0 + $1.value }
        let averageValue = completions.isEmpty ? 0.0 : Double(totalValue) / Double(completions.count)
        
        let expectedDays = getExpectedCompletions(for: period)
        let completionRate = expectedDays > 0 ? Double(completed) / Double(expectedDays) : 0.0
        
        return HabitStats(
            totalCompletions: completed,
            partialCompletions: partial,
            missedDays: missed,
            skippedDays: skipped,
            totalValue: totalValue,
            averageValue: averageValue,
            completionRate: completionRate,
            currentStreak: habit.currentStreak,
            longestStreak: habit.longestStreak
        )
    }
    
    private func getExpectedCompletions(for period: DateInterval) -> Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: period.start, to: period.end).day ?? 0
        
        switch habit.frequency {
        case .daily:
            return days
        case .weekly:
            return days / 7
        case .monthly:
            let months = calendar.dateComponents([.month], from: period.start, to: period.end).month ?? 0
            return months
        case .custom:
            return days // Simplified for example
        }
    }
}


