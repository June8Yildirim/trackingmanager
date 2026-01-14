//
//  DailyMoodCalendar.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import Foundation

// MARK: - Daily Mood Calendar Model
struct DailyMoodCalendar: Identifiable {
    var id: UUID = UUID()
    let date: Date
    let dayOfMonth: String
    let moodType: MoodType?
    let isToday: Bool
    let hasMood: Bool
    
    init(date: Date, moodType: MoodType?, calendar: Calendar = Calendar.current) {
        self.date = date
        self.moodType = moodType
        self.dayOfMonth = calendar.component(.day, from: date).description
        self.isToday = calendar.isDate(date, inSameDayAs: Date())
        self.hasMood = moodType != nil
    }
}


