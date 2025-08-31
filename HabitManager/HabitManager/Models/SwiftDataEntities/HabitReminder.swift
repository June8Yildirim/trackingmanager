//
//  HabitReminder.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftUI
import SwiftData



@Model
final class HabitReminder {
    var id: UUID
    var time: Date
    var isEnabled: Bool
    var message: String?
    var soundName: String?
    var daysOfWeek: [WeekDay] // Which days this reminder is active
    
    // Relationship
    var habit: Habit?
    
    init(
        habit: Habit,
        time: Date,
        message: String? = nil,
        daysOfWeek: [WeekDay] = WeekDay.allCases
    ) {
        self.id = UUID()
        self.habit = habit
        self.time = time
        self.isEnabled = true
        self.message = message
        self.soundName = nil
        self.daysOfWeek = daysOfWeek
    }
}
