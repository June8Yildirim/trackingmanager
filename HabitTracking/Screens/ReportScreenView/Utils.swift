//
//  Utils.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//
import SwiftUI
import Foundation
import SwiftData
import Charts

 func getPeriodDates(for period: TimePeriod) -> DateInterval {
    let calendar = Calendar.current
    let now = Date()
    
    switch period {
    case .week:
        return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
    case .month:
        return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
    case .year:
        return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
    }
}

 func getMoodEmoji(for value: Double) -> String {
    switch value {
    case 4.5...5.0: return "😄"
    case 3.5..<4.5: return "😊"
    case 2.5..<3.5: return "😐"
    case 1.5..<2.5: return "😔"
    default: return "😢"
    }
}

 func getMoodDescription(for value: Double) -> String {
    switch value {
    case 4.5...5.0: return "Very Happy"
    case 3.5..<4.5: return "Happy"
    case 2.5..<3.5: return "Neutral"
    case 1.5..<2.5: return "Sad"
    default: return "Very Sad"
    }
}

 func getCompletionStats(for habit: Habit, period: TimePeriod) -> (completed: Int, expected: Int, rate: Double) {
    let dateInterval = getPeriodDates(for: period)
    let expected = habit.getExpectedCompletions(for: dateInterval)
    let completed = habit.completions.filter { completion in
        dateInterval.contains(completion.date) && completion.status == .completed
    }.count
    
    let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
    
    return (completed, expected, rate)
}


 

 func updateCachedStats(
    selectedPeriod: TimePeriod,
    activeHabits: [Habit],
    moods: [Mood]
 ) -> (stats: (completed: Int, total: Int), averageMood: Double?, cacheKey: String) {
    let period = getPeriodDates(for: selectedPeriod)
    let relevantHabits = activeHabits.filter { habit in
        habit.startDate <= period.end &&
        (habit.endDate == nil || habit.endDate! >= period.start)
    }
    
    var completed = 0
    var total = 0
    
    for habit in relevantHabits {
        let expectedCompletions = habit.getExpectedCompletions(for: period)
        let actualCompletions = habit.completions.filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        total += expectedCompletions
        completed += actualCompletions
    }
    
    let cachedCompletionStats = (completed, total)
    
    // Calculate average mood
    let relevantMoods = moods.filter { period.contains($0.moodDate) }
    let cachedAverageMood: Double?
    if !relevantMoods.isEmpty {
        let moodValues = relevantMoods.map { mood -> Int in
            switch mood.moodType {
            case .verySad: return 1
            case .sad: return 2
            case .neutral: return 3
            case .happy: return 4
            case .veryHappy: return 5
            }
        }
        cachedAverageMood = Double(moodValues.reduce(0, +)) / Double(moodValues.count)
    } else {
        cachedAverageMood = nil
    }
    
    let cacheKey = "\(selectedPeriod.rawValue)-\(activeHabits.count)-\(moods.count)"
    
    return (stats: cachedCompletionStats, averageMood: cachedAverageMood, cacheKey: cacheKey)
}
