//
//  WeekCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData

// MARK: - Week Calendar View

struct WeekCalendarView: View {
    let habits: [Habit]
    let colorScheme: ColorScheme
    
    @State private var selectedWeek: Date = Date()
    private let calendar = Calendar.current
    
    private var weekInterval: DateInterval {
        calendar.dateInterval(of: .weekOfYear, for: selectedWeek) ?? DateInterval(start: selectedWeek, end: selectedWeek)
    }
    
    private var weekDays: [Date] {
        return DateUtils.weekDays(for: selectedWeek, calendar: calendar)
    }
    
    private var weekRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        
        if let first = weekDays.first, let last = weekDays.last {
            let yearFormatter = DateFormatter()
            yearFormatter.dateFormat = "yyyy"
            
            if yearFormatter.string(from: first) == yearFormatter.string(from: last) {
                return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
            } else {
                return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
            }
        }
        return ""
    }
    
    private func isCompleted(habit: Habit, date: Date) -> Bool {
        return HabitUtils.isCompleted(habit: habit, date: date, calendar: calendar)
    }
    
    private var weekNavigationHeader: some View {
        HStack {
            Button(action: {
                selectedWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: selectedWeek) ?? selectedWeek
            }) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .padding(8)
                    .background(Color.backgroundSecondary(for: colorScheme))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(weekRangeText)
                .font(.system(.title3, design: .serif).weight(.medium))
                .foregroundColor(Color.textPrimary(for: colorScheme))
            
            Spacer()
            
            Button(action: {
                selectedWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: selectedWeek) ?? selectedWeek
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
            weekNavigationHeader
            
            if habits.isEmpty {
                emptyStateView
            } else {
                habitsListView
            }
        }
    }
    
    private var habitsListView: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                ForEach(habits, id: \.id) { habit in
                    WeekHabitCardView(
                        habit: habit,
                        weekDays: weekDays,
                        colorScheme: colorScheme,
                        isCompleted: isCompleted
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Week Habit Card View (for Grid)

struct WeekHabitCardView: View {
    let habit: Habit
    let weekDays: [Date]
    let colorScheme: ColorScheme
    let isCompleted: (Habit, Date) -> Bool
    
    private var completedCount: Int {
        weekDays.filter { isCompleted(habit, $0) }.count
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HabitCardHeader(habit: habit)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(completedCount)")
                    .font(.title2.weight(.medium).monospacedDigit())
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                Text("of 7 days")
                    .font(.caption)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                Spacer(minLength: 4)
                HabitCardStreak(streak: habit.currentStreak)
            }

            // Days (single row)
            HStack(spacing: 0) {
                ForEach(Array(weekDays.enumerated()), id: \.offset) { _, date in
                    CompactDayView(
                        habit: habit,
                        date: date,
                        colorScheme: colorScheme,
                        isCompleted: isCompleted(habit, date)
                    )
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .identityCard(tint: habit.swiftUIColor)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(habit.name), \(completedCount) of 7 days")
    }
}

// MARK: - Compact Day View

struct CompactDayView: View {
    let habit: Habit
    let date: Date
    let colorScheme: ColorScheme
    let isCompleted: Bool
    
    private var dayLetter: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEEE" // Single letter day
        return formatter.string(from: date)
    }
    
    private var isToday: Bool { Calendar.current.isDateInToday(date) }

    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text(dayLetter)
                .font(.system(size: 10, weight: isToday ? .semibold : .regular))
                .foregroundColor(isToday ? Color.textPrimary(for: colorScheme) : Color.textTertiary(for: colorScheme))

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(isCompleted ? habit.swiftUIColor : habit.swiftUIColor.opacity(0.14))
                .frame(width: 16, height: 16)
                .overlay {
                    if isToday && !isCompleted {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(habit.swiftUIColor.opacity(0.7), lineWidth: 1)
                    }
                }
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(isCompleted ? 1 : 0)
                )
        }
    }
}
