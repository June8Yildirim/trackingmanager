//
//  DailyHabitStatus.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI

// MARK: - Daily Habit Status
@Model final class DailyHabitStatus {
    var id: UUID
    var date: Date
    var status: HabitStatus
    var createdAt: Date
    var updatedAt: Date?
    var completionTime: Date? // When it was actually completed
    var notes: String?
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        date: Date,
        status: HabitStatus = .paused,
        completionTime: Date? = nil,
        notes: String? = nil,
        habit: Habit? = nil
    ) {
        self.id = id
        self.date = date
        self.status = status
        self.completionTime = completionTime
        self.notes = notes
        self.habit = habit
        self.createdAt = Date()
        self.updatedAt = nil
    }
    
    func updateStatus(to newStatus: HabitStatus, completionTime: Date? = nil, notes: String? = nil) {
        self.status = newStatus
        self.completionTime = completionTime
        if let notes = notes {
            self.notes = notes
        }
        self.updatedAt = Date()
    }
}

//// IMPROVED: Daily habit status tracking
//@Model final class DailyHabitStatus {
//    var id: UUID
//    var date: Date
//    var status: HabitStatus
//    var createdAt: Date
//    var updatedAt: Date?
//    
//    // Relationship
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        date: Date,
//        status: HabitStatus,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.date = date
//        self.status = status
//        self.habit = habit
//        self.createdAt = Date()
//    }
//}
