//
//  HeatmapCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct HeatmapCalendarView: View {
    let habits: [Habit]
    let period: TimePeriod
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var cachedData: [(date: Date, count: Int)] = []
    @State private var cachedMaxCompletions: Int = 1
    @State private var cacheKey: String = ""
    
    private var calendarData: [(date: Date, count: Int)] {
        let newKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + $1.completions.count })"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedData
    }
    
    private var maxCompletions: Int {
        let _ = calendarData // Trigger cache update if needed
        return cachedMaxCompletions
    }
    
    private func updateCache() {
        let calendar = Calendar.current
        let now = Date()
        var data: [(Date, Int)] = []
        
        let daysToShow: Int
        var startDate: Date
        
        switch period {
        case .week:
            daysToShow = 7
            startDate = calendar.date(byAdding: .day, value: -6, to: now) ?? now
        case .month:
            daysToShow = 30
            startDate = calendar.date(byAdding: .day, value: -29, to: now) ?? now
        case .year:
            // Limit to last 52 weeks instead of 365 days for better performance
            daysToShow = 364 // 52 weeks
            startDate = calendar.date(byAdding: .day, value: -363, to: now) ?? now
        }
        
        // Pre-filter all completions for better performance
        let allCompletions: [(date: Date, habitId: UUID)] = habits.flatMap { habit in
            habit.completions.filter { $0.status == .completed }
                .map { (calendar.startOfDay(for: $0.date), habit.id) }
        }
        
        // Group completions by date
        var completionCounts: [Date: Int] = [:]
        for (date, _) in allCompletions {
            completionCounts[date, default: 0] += 1
        }
        
        for dayOffset in 0..<daysToShow {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startDate) {
                let dayStart = calendar.startOfDay(for: date)
                let count = completionCounts[dayStart] ?? 0
                data.append((date: dayStart, count: count))
            }
        }
        
        cachedData = data
        cachedMaxCompletions = data.map { $0.1 }.max() ?? 1
        cacheKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + $1.completions.count })"
    }
    
    private var columns: Int {
        switch period {
        case .week: return 7
        case .month: return 7
        case .year: return 53 // 52 weeks + 1
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title and legend
            HStack {
                Text("Activity Heatmap")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
                Spacer()
                
                // Legend
                HStack(spacing: 4) {
                    Text("Less")
                        .font(.caption2)
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                    
                    ForEach(0..<5) { level in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(getColorForLevel(level))
                            .frame(width: 10, height: 10)
                    }
                    
                    Text("More")
                        .font(.caption2)
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                }
            }
            
            // Calendar grid
            let data = calendarData
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: columns), spacing: 2) {
                ForEach(data.indices, id: \.self) { index in
                    let item = data[index]
                    let date = item.0
                    let count = item.1
                    
                    let isToday = Calendar.current.isDate(date, inSameDayAs: Date())
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(getColorForCount(count))
                        .frame(width: 10, height: 10)
                        .overlay(
                            Group {
                                if isToday {
                                    RoundedRectangle(cornerRadius: 2)
                                        .stroke(Color.blue, lineWidth: 1.5)
                                }
                            }
                        )
                }
            }
            .onAppear {
                updateCache()
            }
            
            // Month labels (for year view)
            if period == .year {
                HStack(spacing: 0) {
                    ForEach(monthLabels, id: \.self) { label in
                        Text(label)
                            .font(.caption2)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(colorScheme == .light ? Color.lightBackground : Color.darkBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primaryBorderLight.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var calendar: Calendar {
        Calendar.current
    }
    
    private var monthLabels: [String] {
        let calendar = Calendar.current
        let now = Date()
        var labels: [String] = []
        var currentDate = calendar.date(byAdding: .day, value: -364, to: now) ?? now
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        
        for _ in 0..<12 {
            labels.append(formatter.string(from: currentDate))
            currentDate = calendar.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
        }
        
        return labels
    }
    
    private func getColorForCount(_ count: Int) -> Color {
        if count == 0 {
            return Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.1)
        }
        
        let intensity = Double(count) / Double(max(maxCompletions, 1))
        
        if intensity >= 0.75 {
            return Color.green.opacity(0.9)
        } else if intensity >= 0.5 {
            return Color.green.opacity(0.7)
        } else if intensity >= 0.25 {
            return Color.green.opacity(0.5)
        } else {
            return Color.green.opacity(0.3)
        }
    }
    
    private func getColorForLevel(_ level: Int) -> Color {
        switch level {
        case 0: return Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.1)
        case 1: return Color.green.opacity(0.3)
        case 2: return Color.green.opacity(0.5)
        case 3: return Color.green.opacity(0.7)
        default: return Color.green.opacity(0.9)
        }
    }
    
    private func tooltipText(for date: Date, count: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return "\(formatter.string(from: date)): \(count) completions"
    }
}

