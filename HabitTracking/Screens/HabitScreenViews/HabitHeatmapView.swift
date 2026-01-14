//
//  HabitHeatmapView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

struct HabitHeatmapView: View {
    let habit: Habit
    @Environment(\.colorScheme) private var colorScheme
    
    private var heatmapData: [Bool] {
        let calendar = Calendar.current
        let now = Date()
        var data: [Bool] = []
        
        // Last 30 days
        for dayOffset in -29...0 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                let dayStart = calendar.startOfDay(for: date)
                let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
                
                let isCompleted = (habit.completions ?? []).contains { completion in
                    completion.status == .completed &&
                    completion.date >= dayStart &&
                    completion.date < dayEnd
                }
                
                data.append(isCompleted)
            }
        }
        
        return data
    }
    
    var body: some View {
        let data = heatmapData
        let columns = 7 // 7 days per week
        
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: columns), spacing: 2) {
            ForEach(0..<data.count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(data[index] ? habit.swiftUIColor : Color.primaryBorderLight.opacity(colorScheme == .dark ? 0.15 : 0.2))
                    .frame(width: 8, height: 8)
            }
        }
    }
}
