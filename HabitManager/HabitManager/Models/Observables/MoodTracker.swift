import Foundation
import Observation
import SwiftData
//
//  MoodTracker.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//
import SwiftUI

// MARK: - Mood Tracking Manager
@Observable class MoodTracker {

    private var modelContext: ModelContext
    //    Query private var fetchedMoods: [Mood]
    var calenderMoods: [DailyMoodCalendar] = []
    var moods: [Mood] = []

    init(
        modelContext: ModelContext,
        calenderMoods: [DailyMoodCalendar] = [],
        moods: [Mood] = []
    ) {
        self.modelContext = modelContext
        self.calenderMoods = calenderMoods
        self.moods = moods
        fetchAllData()
    }

    private func fetchAllMoods() {
        let descriptor = FetchDescriptor<Mood>(sortBy: [
            SortDescriptor(\.createdAt, order: .reverse)
        ])
        do {
            moods = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch moods: \(error)")
            moods = []
        }
    }

    private func fetchAllMoodCalendar() {
        let descriptor = FetchDescriptor<DailyMoodCalendar>(sortBy: [
            SortDescriptor(\.date, order: .reverse)
        ])
        do {
            calenderMoods = try modelContext.fetch(descriptor)
        } catch {
            print("Failed to fetch mood calendar: \(error)")
            calenderMoods = []
        }
    }
    // Fetch all data
    func fetchAllData() {
        fetchAllMoods()
        fetchAllMoodCalendar()
    }
    func addMood(_ moodType: MoodType, note: String? = nil) {
        let mood = Mood(moodType: moodType, note: note)
        modelContext.insert(mood)
        do{
            try modelContext.save()
        }catch{
            print(error.localizedDescription)
        }
        fetchAllData()
    }

    func getMood(for date: Date) -> Mood? {
        let calendar = Calendar.current
        return moods.first { calendar.isDate($0.moodDate, inSameDayAs: date) }
    }

    func getMoodsForWeek() -> [Date: Mood] {
        let calendar = Calendar.current
        let weekStart = Date().startOfWeek
        let weekEnd = Date().endOfWeek

        var weeklyMoods: [Date: Mood] = [:]

        for entry in moods {
            if entry.moodDate >= weekStart && entry.moodDate <= weekEnd {
                let dayStart = calendar.startOfDay(for: entry.moodDate)
                weeklyMoods[dayStart] = entry
            }
        }
        return weeklyMoods
    }

    func getMoodStats() -> (positive: Int, neutral: Int, negative: Int) {
        var positive = 0
        var neutral = 0
        var negative = 0

        for entry in moods {
            switch entry.moodType.category {
            case .positive: positive += 1
            case .neutral: neutral += 1
            case .negative: negative += 1
            }
        }

        return (positive, neutral, negative)
    }
}

// MARK: - Predefined Mood Groups for Easy Selection
extension MoodType {
    static var basicMoods: [MoodType] {
        [.happy, .neutral, .sad, .angry, .tired, .anxious]
    }

    static var positiveMoods: [MoodType] {
        [
            .ecstatic, .happy, .content, .relaxed, .grateful, .loved, .proud,
            .excited, .peaceful,
        ]
    }

    static var negativeMoods: [MoodType] {
        [
            .tired, .anxious, .sad, .angry, .sick, .stressed, .overwhelmed,
            .lonely,
        ]
    }

    static var productiveMoods: [MoodType] {
        [.productive, .creative, .motivated]
    }
}

// MARK: - Monthly Mood Data Extension
extension MoodTracker {
    func getMonthlyMoods(month: Date = Date()) -> [Date: Mood] {
        let calendar = Calendar.current
        let monthStart = month.startOfMonth
        let monthEnd = month.endOfMonth

        var monthlyMoods: [Date: Mood] = [:]

        for entry in moods {
            if entry.moodDate >= monthStart && entry.moodDate <= monthEnd {
                let dayStart = calendar.startOfDay(for: entry.moodDate)
                monthlyMoods[dayStart] = entry
            }
        }

        return monthlyMoods
    }

    func getMonthlyMoodStats(month: Date = Date()) -> (
        positive: Int, neutral: Int, negative: Int, total: Int
    ) {
        let monthlyMoods = getMonthlyMoods(month: month)
        var positive = 0
        var neutral = 0
        var negative = 0

        for (_, entry) in monthlyMoods {
            switch entry.moodType.category {
            case .positive: positive += 1
            case .neutral: neutral += 1
            case .negative: negative += 1
            }
        }

        return (positive, neutral, negative, monthlyMoods.count)
    }

    // Add or update mood
    func addOrUpdateMood(
        for date: Date,
        moodType: MoodType,
        note: String? = nil
    ) {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)

        // Check if mood already exists for this date
        if let existingMoodIndex = moods.firstIndex(where: {
            calendar.isDate($0.moodDate, inSameDayAs: date)
        }) {
            // Update existing mood
            let existingMood = moods[existingMoodIndex]
            existingMood.moodType = moodType
            existingMood.note = note
            existingMood.updatedAt = Date()
        } else {
            // Create new mood
            let newMood = Mood(date: dayStart, moodType: moodType, note: note)
            modelContext.insert(newMood)
        }
        do{
            try modelContext.save()
        }catch{
            print(error.localizedDescription)
        }
        fetchAllData()
    }

    func getMonthlyMoodCalendar(month: Date = Date()) -> [DailyMoodCalendar] {
        let calendar = Calendar.current
        let monthStart = month.startOfMonth
        let monthEnd = month.endOfMonth

        var currentDate = monthStart
        var monthlyCalendar: [DailyMoodCalendar] = []

        while currentDate <= monthEnd {
            let dayStart = calendar.startOfDay(for: currentDate)
            let moodEntry = moods.first {
                calendar.isDate($0.moodDate, inSameDayAs: currentDate)
            }

            let dayCalendar = DailyMoodCalendar(
                date: currentDate,
                moodType: moodEntry?.moodType,
                note: moodEntry?.note
            )

            monthlyCalendar.append(dayCalendar)
            currentDate = calendar.date(
                byAdding: .day,
                value: 1,
                to: currentDate
            )!
        }

        return monthlyCalendar
    }

    func getMoodStreaks() -> (currentStreak: Int, longestStreak: Int) {
        let calendar = Calendar.current
        let sortedEntries = moods.sorted { $0.moodDate < $1.moodDate }

        var currentStreak = 0
        var longestStreak = 0
        var tempStreak = 0
        var previousDate: Date?

        for entry in sortedEntries {
            let entryDate = calendar.startOfDay(for: entry.moodDate)

            if let prevDate = previousDate {
                let daysDifference =
                    calendar.dateComponents(
                        [.day],
                        from: prevDate,
                        to: entryDate
                    ).day ?? 0

                if daysDifference == 1 {
                    // Consecutive day
                    tempStreak += 1
                } else if daysDifference > 1 {
                    // Streak broken
                    longestStreak = max(longestStreak, tempStreak)
                    tempStreak = 1
                }
            } else {
                tempStreak = 1
            }

            previousDate = entryDate
        }

        longestStreak = max(longestStreak, tempStreak)

        // Check current streak (from today backwards)
        let today = calendar.startOfDay(for: Date())
        var checkDate = today
        currentStreak = 0

        while true {
            let hasEntry = moods.contains {
                calendar.isDate($0.moodDate, inSameDayAs: checkDate)
            }
            if hasEntry {
                currentStreak += 1
                checkDate = calendar.date(
                    byAdding: .day,
                    value: -1,
                    to: checkDate
                )!
            } else {
                break
            }
        }

        return (currentStreak, longestStreak)
    }
}
