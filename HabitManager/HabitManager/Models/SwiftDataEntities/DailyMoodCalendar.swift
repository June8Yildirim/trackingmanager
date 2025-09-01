//
//  DailyMoodCalendar.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//
import SwiftUI
import SwiftData


// MARK: - Monthly Calendar Model
@Model
class DailyMoodCalendar {
    var id: UUID
    var date: Date
    var moodType: MoodType?
    var note: String?

    init(id: UUID = UUID(), date: Date, moodType: MoodType? = nil, note: String? = nil) {
        self.id = id
        self.date = date
        self.moodType = moodType
        self.note = note
    }
    
    var dayOfMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    var hasMood: Bool {
        moodType != nil
    }
}
//struct DailyMoodCalendar: Identifiable {
//    let id = UUID()
//    let date: Date
//    let moodType: MoodType?
//    let note: String?
//
//    var dayOfMonth: String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "d"
//        return formatter.string(from: date)
//    }
//
//    var dayOfWeek: String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "EEE"
//        return formatter.string(from: date)
//    }
//
//    var isToday: Bool {
//        Calendar.current.isDateInToday(date)
//    }
//
//    var hasMood: Bool {
//        moodType != nil
//    }
//}
