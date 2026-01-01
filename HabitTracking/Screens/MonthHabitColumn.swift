//
//  MonthHabitColumn.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//


import SwiftUI
import SwiftData
import Charts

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
                    .fill(completed ? habit.swiftUIColor.opacity(0.9) : Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.15))
                    .frame(width: 10, height: 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2)
                            .stroke(completed ? habit.swiftUIColor.opacity(0.3) : Color.clear, lineWidth: 0.5)
                    )
            }
        }
        .padding(.trailing, 4)
    }
}