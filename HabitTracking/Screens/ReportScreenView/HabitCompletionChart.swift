//
//  HabitCompletionChart.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData
import Charts

struct HabitCompletionChart: View {
    let habits: [Habit]
    let period: ReportScreen.TimePeriod
    
    @Environment(\.colorScheme) private var colorScheme
    @State private var cachedChartData: [(day: Date, count: Int)] = []
    @State private var cacheKey: String = ""
    
    private var chartData: [(day: Date, count: Int)] {
        let newKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + ($1.completions ?? []).count })"
        if newKey != cacheKey {
            updateChartCache()
        }
        return cachedChartData
    }
    private func updateChartCache() {
        let calendar = Calendar.current
        let periodInterval = ReportViewUtils.getPeriodDates(for: period)
        
        // Pre-filter completions for better performance
        let allCompletions = habits.flatMap { habit in
            (habit.completions ?? []).filter { $0.status == .completed }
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
        cacheKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + ($1.completions ?? []).count })"
    }
    
    var body: some View {
        Chart {
            ForEach(chartData, id: \.day) { data in
                LineMark(
                    x: .value("Day", data.day, unit: .day),
                    y: .value("Completions", data.count)
                )
                .foregroundStyle(Color.accent)
                .interpolationMethod(.catmullRom)
                
                AreaMark(
                    x: .value("Day", data.day, unit: .day),
                    y: .value("Completions", data.count)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.accent.opacity(0.2), Color.accent.opacity(0.0)],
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
    }
    
}
