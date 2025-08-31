//
//  CompletedHabit.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//
//

import Foundation
import SwiftData

// MARK: - Completed Habit
@Model final class CompletedHabit {
    var id: UUID
    var completedDate: Date
    var completedAt: Date
    var notes: String?
    var createdAt: Date
    var duration: TimeInterval? // For timed habits
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        completedDate: Date,
        completedAt: Date = Date(),
        notes: String? = nil,
        duration: TimeInterval? = nil,
        habit: Habit? = nil
    ) {
        self.id = id
        self.completedDate = completedDate
        self.completedAt = completedAt
        self.notes = notes
        self.duration = duration
        self.habit = habit
        self.createdAt = Date()
    }
}





//
//@Model final class CompletedHabit {
//    var id: UUID
//    var completedDate: Date
//    var completedAt: Date
//    var notes: String?
//    var createdAt: Date = Date()
//    
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        completedDate: Date,
//        completedAt: Date = Date(),
//        notes: String? = nil,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.completedDate = completedDate
//        self.completedAt = completedAt
//        self.notes = notes
//        self.habit = habit
//    }
//}
