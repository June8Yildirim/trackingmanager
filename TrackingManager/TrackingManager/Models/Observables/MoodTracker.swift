//
//  MoodTracker.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-26.
//
import SwiftUI

// MARK: - Mood Tracking Manager
@Observable class MoodTracker {
    var entries: [MoodEntry] = []
    
    func addMood(_ mood: MoodType, note: String? = nil) {
        let entry = MoodEntry(mood: mood, note: note)
        entries.append(entry)
    }
    
    func getMood(for date: Date) -> MoodEntry? {
        let calendar = Calendar.current
        return entries.first { calendar.isDate($0.date, inSameDayAs: date) }
    }
    
    func getMoodsForWeek() -> [Date: MoodEntry] {
        let calendar = Calendar.current
        let weekStart = Date().startOfWeek
        let weekEnd = Date().endOfWeek
        
        var weeklyMoods: [Date: MoodEntry] = [:]
        
        for entry in entries {
            if entry.date >= weekStart && entry.date <= weekEnd {
                let dayStart = calendar.startOfDay(for: entry.date)
                weeklyMoods[dayStart] = entry
            }
        }
        
        return weeklyMoods
    }
    
    func getMoodStats() -> (positive: Int, neutral: Int, negative: Int) {
        var positive = 0, neutral = 0, negative = 0
        
        for entry in entries {
            switch entry.mood.category {
            case .positive: positive += 1
            case .neutral: neutral += 1
            case .negative: negative += 1
            }
        }
        
        return (positive, neutral, negative)
    }
}
