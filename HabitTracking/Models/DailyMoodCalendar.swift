//
//  DailyMoodCalendar.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import Foundation
import SwiftUI

// MARK: - Daily Mood Calendar Model
struct DailyMoodCalendar: Identifiable {
    /// Identified by its day, so a cell keeps its identity when the calendar refreshes
    /// (and can animate when that day's mood changes) instead of being replaced.
    var id: Date { date }
    let date: Date
    let dayOfMonth: String
    let moodType: MoodType?
    let isToday: Bool
    let hasMood: Bool
    /// A custom mood's emoji and color, when the day has one.
    var customEmoji: String? = nil
    var customColorHex: String? = nil

    var emoji: String? { customEmoji ?? moodType?.emoji }
    var color: Color? { customColorHex.map { Color(hex: $0) } ?? moodType?.color }

    init(date: Date, mood: Mood?, calendar: Calendar = Calendar.current) {
        self.init(date: date, moodType: mood?.moodType, calendar: calendar)
        customEmoji = mood?.customEmoji
        customColorHex = mood?.customColorHex
    }

    init(date: Date, moodType: MoodType?, calendar: Calendar = Calendar.current) {
        self.date = date
        self.moodType = moodType
        self.dayOfMonth = calendar.component(.day, from: date).description
        self.isToday = calendar.isDate(date, inSameDayAs: Date())
        self.hasMood = moodType != nil
    }
}


