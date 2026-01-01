//
//  MoodTracker.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData
import Foundation

@Observable
class MoodTracker {
    var moods: [Mood] = []
    private let modelContext: ModelContext
    private let calendar = Calendar.current
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadMoods()
    }
    
    private func loadMoods() {
        let descriptor = FetchDescriptor<Mood>(
            sortBy: [SortDescriptor(\.moodDate, order: .reverse)]
        )
        do {
            moods = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to load moods: \(error)")
            moods = []
        }
    }
    
    func getMood(for date: Date) -> Mood? {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return moods.first { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }
    }
    
    func addOrUpdateMood(for date: Date, moodType: MoodType, note: String? = nil) {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        // Check if mood already exists for this date
        if let existingMood = moods.first(where: { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }) {
            // Update existing mood
            existingMood.moodType = moodType
            existingMood.note = note
            existingMood.updatedAt = Date()
        } else {
            // Create new mood
            let newMood = Mood(date: dayStart, moodType: moodType, note: note)
            modelContext.insert(newMood)
            moods.append(newMood)
            moods.sort { $0.moodDate > $1.moodDate }
        }
        
        do {
            try modelContext.save()
            loadMoods() // Reload to ensure data is in sync
        } catch {
            print("Failed to save mood: \(error)")
        }
    }
    
    func deleteMood(for date: Date) {
        if let mood = getMood(for: date) {
            modelContext.delete(mood)
            moods.removeAll { $0.id == mood.id }
            
            do {
                try modelContext.save()
                loadMoods() // Reload to ensure data is in sync
            } catch {
                print("Failed to delete mood: \(error)")
            }
        }
    }
    
    struct MonthlyMoodStats {
        let positive: Int
        let neutral: Int
        let negative: Int
        let total: Int
    }
    
    func getMonthlyMoodStats(month: Date) -> MonthlyMoodStats {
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
        
        return MonthlyMoodStats(
            positive: positive,
            neutral: neutral,
            negative: negative,
            total: monthMoods.count
        )
    }
    
    func getMonthlyMoodCalendar(month: Date) -> [DailyMoodCalendar] {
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
    
    struct MoodStreaks {
        let currentStreak: Int
        let longestStreak: Int
    }
    
    func getMoodStreaks() -> MoodStreaks {
        guard !moods.isEmpty else {
            return MoodStreaks(currentStreak: 0, longestStreak: 0)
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
        
        return MoodStreaks(currentStreak: currentStreak, longestStreak: longestStreak)
    }
}

