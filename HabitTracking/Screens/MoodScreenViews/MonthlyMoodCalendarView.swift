//
//  MonthlyMoodCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftData
import SwiftUI

// MARK: - SwiftUI View for Monthly Mood Calendar
struct MonthlyMoodCalendarView: View {
    let moods: [Mood]
    @State private var isShowingMoodSheet = false // New trigger
    @State private var currentMonth: Date = Date()
    @State private var selectedMood: MoodType?
    @Binding var selectedDate: Date
    @State private var noteText = ""
    @State private var hasAppeared = false

    private let calendar = Calendar.current
    var body: some View {
        VStack {
            // Month Navigation
            HStack {
                Button(action: { currentMonth = currentMonth.previousMonth() })
                {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                }

                Text(currentMonth.monthYearString)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)

                Button(action: { currentMonth = currentMonth.nextMonth() }) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                }
            }
            .padding()

            // Selected Date Header with Mood Info
            VStack {
                Text(selectedDate.formatted(date: .complete, time: .omitted))
                    .font(.headline)

                if let mood = getMood(for: selectedDate) {
                    HStack {
                        Text(mood.moodType.emoji)
                            .font(.title2)
                        Text(mood.moodType.rawValue.capitalized)
                            .font(.subheadline)
                            .foregroundColor(mood.moodType.color)
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.top)
        
            // Month Stats
            let stats = getMonthlyMoodStats(month: currentMonth)
            HStack {
                StatView(
                    count: stats.positive,
                    label: "Positive",
                    color: .green
                )
                StatView(count: stats.neutral, label: "Neutral", color: .blue)
                StatView(count: stats.negative, label: "Negative", color: .red)
                StatView(count: stats.total, label: "Total", color: .gray)
            }
            .padding(.horizontal)

            // Calendar Grid
            let monthlyCalendar = getMonthlyMoodCalendar(month: currentMonth)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible()), count: 7),
                spacing: 8
            ) {
                // Weekday headers
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) {
                    day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }

                // Calendar days
                ForEach(monthlyCalendar) { day in
                    DayMoodCell(dailyMood: day, selectedDate: $selectedDate)
                      
                }
            }
            .padding()

            // Streak Info
            let streaks = getMoodStreaks()
            HStack {
                StreakView(
                    count: streaks.current,
                    label: "Current Streak"
                )
                StreakView(
                    count: streaks.longest,
                    label: "Longest Streak"
                )
            }
            .padding()
        }
        .onAppear {
            hasAppeared = true
        }
        .onChange(of: selectedDate) {
            loadSelectedDateMood()
//            if hasAppeared {
//                    isShowingMoodSheet = true
//                }
            isShowingMoodSheet = true
        }
        .sheet(isPresented: $isShowingMoodSheet) {
            MoodSelectionSheet(
                selectedDate: selectedDate,
                selectedMood: $selectedMood,
                noteText: $noteText,
             )
        }
    }
    
    private func getMood(for date: Date) -> Mood? {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return moods.first { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }
    }
    
    private func getMonthlyMoodStats(month: Date) -> (positive: Int, neutral: Int, negative: Int, total: Int) {
        let monthStart = month.startOfMonth(using: calendar)
        let monthEnd = month.endOfMonth(using: calendar)
        
        let monthMoods = moods.filter { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= monthStart && moodDay <= monthEnd
        }
        
        var positive = 0
        var neutral = 0
        var negative = 0
        
        for mood in monthMoods {
            switch mood.moodType.category {
            case .positive:
                positive += 1
            case .neutral:
                neutral += 1
            case .negative:
                negative += 1
            }
        }
        
        return (positive, neutral, negative, monthMoods.count)
    }
    
    private func getMonthlyMoodCalendar(month: Date) -> [DailyMoodCalendar] {
        let monthStart = month.startOfMonth(using: calendar)
        
        // Get the first day of the week for the month start
        let firstDayOfMonth = calendar.component(.weekday, from: monthStart)
        let daysToSubtract = (firstDayOfMonth + 5) % 7 // Adjust for Sunday = 1
        
        guard let calendarStart = calendar.date(byAdding: .day, value: -daysToSubtract, to: monthStart) else {
            return []
        }
        
        // Calculate total days to show (usually 35 or 42 days for a full calendar grid)
        let daysInMonth = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let totalDays = ((daysInMonth + daysToSubtract + 6) / 7) * 7
        
        var calendarDays: [DailyMoodCalendar] = []
        
        for dayOffset in 0..<totalDays {
            if let currentDate = calendar.date(byAdding: .day, value: dayOffset, to: calendarStart) {
                let mood = getMood(for: currentDate)
                calendarDays.append(DailyMoodCalendar(date: currentDate, moodType: mood?.moodType, calendar: calendar))
            }
        }
        
        return calendarDays
    }
    
    private func getMoodStreaks() -> (current: Int, longest: Int) {
        guard !moods.isEmpty else {
            return (0, 0)
        }
        
        let sortedMoods = moods.sorted { $0.moodDate > $1.moodDate }
        
        // Calculate current streak
        var currentStreak = 0
        let today = calendar.startOfDay(for: Date())
        var checkDate = today
        
        for mood in sortedMoods {
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            if calendar.isDate(moodDay, inSameDayAs: checkDate) {
                currentStreak += 1
                if let previousDay = calendar.date(byAdding: .day, value: -1, to: checkDate) {
                    checkDate = previousDay
                } else {
                    break
                }
            } else if moodDay < checkDate {
                // Gap found, streak ends
                break
            }
        }
        
        // Calculate longest streak
        var longestStreak = 0
        var tempStreak = 0
        var previousDate: Date?
        
        for mood in sortedMoods.sorted(by: { $0.moodDate < $1.moodDate }) {
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            
            if let prev = previousDate {
                let daysBetween = calendar.dateComponents([.day], from: prev, to: moodDay).day ?? 0
                if daysBetween == 1 {
                    tempStreak += 1
                } else {
                    longestStreak = max(longestStreak, tempStreak)
                    tempStreak = 1
                }
            } else {
                tempStreak = 1
            }
            previousDate = moodDay
        }
        
        longestStreak = max(longestStreak, tempStreak)
        
        return (currentStreak, longestStreak)
    }
    
    private func loadSelectedDateMood() {
        if let mood = getMood(for: selectedDate) {
            selectedMood = mood.moodType
            noteText = mood.note ?? ""
        } else {
            selectedMood = nil
            noteText = ""
        }
    }

}
