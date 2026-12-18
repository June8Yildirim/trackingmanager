//
//  WeekDayView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData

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
                RoundedRectangle(cornerRadius: 12)
                    .fill(fillColor)
                    .frame(width: 44, height: 20)
                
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
