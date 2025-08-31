//
//  ActiveHabit.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//
//

import Foundation
import SwiftData

// MARK: - Active Habit Session (Renamed for clarity)
@Model final class HabitSession {
    var id: UUID
    var createdAt: Date
    var updatedAt: Date?
    var startTime: Date
    var endTime: Date?
    var duration: TimeInterval?
    var isCompleted: Bool
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        startTime: Date = Date(),
        endTime: Date? = nil,
    ) {
        self.id = id
        self.createdAt = Date()
        self.updatedAt = nil
        self.startTime = startTime
        self.endTime = endTime
        self.duration = nil
        self.isCompleted = false 
    }
    
    func complete() {
        guard !isCompleted else { return }
        
        endTime = Date()
        if let end = endTime {
            duration = end.timeIntervalSince(startTime)
        }
        isCompleted = true
        updatedAt = Date()
    }
}




//
//@Model final class ActiveHabit {
//   var id: UUID
//    var createdAt: Date
//    var updatedAt: Date?
//    var startingTime: Date
//    var endingTime: Date
//    var goalActi: Habit
//    
//      init(
//        id: UUID = UUID(),
//        createdAt:Date = Date(),
//        updatedAt: Date? = Date(),
//        startingTime: Date,
//        endingTime: Date,
//        goalActi: Habit
//    ) {
//        self.id = id
//        self.createdAt = createdAt
//        self.updatedAt = updatedAt
//        self.startingTime = startingTime
//        self.endingTime = endingTime
//        self.goalActi = goalActi
//    }
//}
