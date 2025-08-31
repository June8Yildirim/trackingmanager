//
//  ReminderHabit.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//
//

import Foundation
import SwiftData

// MARK: - Reminder Habit
@Model final class ReminderHabit {
    var id: UUID
    var reminderTime: Date
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date?
    var repeatDays: [Weekdays] // Which days to remind
    var message: String? // Custom reminder message
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        reminderTime: Date,
        isActive: Bool = true,
        repeatDays: [Weekdays] = [],
        message: String? = nil,
        habit: Habit? = nil
    ) {
        self.id = id
        self.reminderTime = reminderTime
        self.isActive = isActive
        self.repeatDays = repeatDays
        self.message = message
        self.habit = habit
        self.createdAt = Date()
        self.updatedAt = nil
    }
}


//@Model final class ReminderHabit {
//   var id: UUID
//    var reminderDate: Date  // Note: This should probably be Date? instead of Bool?
//    var isActive: Bool
//    var createdAt: Date
//    var updatedAt: Date?
//    var habit: Habit?
//    
//      init(
//        id: UUID = UUID(),
//        reminderDate: Date = Date(),
//        isActive: Bool = false,
//        createdAt: Date = Date(),
//        updatedAt: Date? = Date(),
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.reminderDate = reminderDate
//        self.isActive = isActive
//        self.createdAt = createdAt
//        self.updatedAt = updatedAt
//        self.habit = habit
//    }
//}
 
