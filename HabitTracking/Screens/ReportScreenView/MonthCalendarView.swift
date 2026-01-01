//
//  MonthCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData

// MARK: - Month Calendar View

struct MonthCalendarView: View {
    let habits: [Habit]
    let colorScheme: ColorScheme
    
    @State private var selectedMonth: Date = Date()
    private let calendar = Calendar.current
    
    private var monthInterval: DateInterval {
        calendar.dateInterval(of: .month, for: selectedMonth) ?? DateInterval(start: selectedMonth, end: selectedMonth)
    }
    
    private var daysInMonth: [Date] {
        return DateUtils.daysInMonth(for: selectedMonth, calendar: calendar)
    }
    
    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedMonth)
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        return HabitUtils.isCompleted(habit: habit, date: date, calendar: calendar)
    }
    
    private var monthNavigationHeader: some View {
        HStack {
            Button(action: {
                selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
            }) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(monthName)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.textPrimary(for: colorScheme))
            
            Spacer()
            
            Button(action: {
                selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
            }) {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(Color.textSecondary(for: colorScheme))
            Text("No active habits")
                .font(.headline)
                .foregroundColor(Color.textSecondary(for: colorScheme))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    var body: some View {
        return VStack(spacing: 16) {
            monthNavigationHeader
            
            if habits.isEmpty {
                emptyStateView
            } else {
                monthCalendarGrid
            }
        }
    }
    
    private func getCompletionStats(for habit: Habit) -> (completed: Int, expected: Int, rate: Double) {
        return HabitUtils.getCompletionStats(for: habit, period: monthInterval, calendar: calendar)
    }
    
    private var monthCalendarGrid: some View {
        let sortedHabits = habits.sorted(by: { habit1, habit2 in
            let stats1 = getCompletionStats(for: habit1)
            let stats2 = getCompletionStats(for: habit2)
            return stats1.completed > stats2.completed
        })
        
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Habit Completions")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    Spacer()
                }
                .padding(.horizontal)
                
                // Repository-style 2-column grid view
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(sortedHabits, id: \.id) { habit in
                        RepositoryHabitCard(
                            habit: habit,
                            period: .month,
                            colorScheme: colorScheme
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
