//
//  SkippedHabit.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//
//

import Foundation
import SwiftData



// MARK: - Skipped Habit
@Model final class SkippedHabit {
    var id: UUID
    var skippedDate: Date
    var reason: String?
    var createdAt: Date
    var skippedAt: Date // When the skip was recorded
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        skippedDate: Date,
        reason: String? = nil,
        habit: Habit? = nil
    ) {
        self.id = id
        self.skippedDate = skippedDate
        self.reason = reason
        self.habit = habit
        self.createdAt = Date()
        self.skippedAt = Date()
    }
}

// MARK: - Habit Category (New)
@Model final class HabitCategory {
    var id: UUID
    var name: String
    var color: String
    var icon: String
    var createdAt: Date
    var isDefault: Bool
    
    @Relationship(inverse: \Habit.categoryModel)
    var habits: [Habit]
    
    init(
        id: UUID = UUID(),
        name: String,
        color: String,
        icon: String = "folder",
        isDefault: Bool = false
    ) {
        self.id = id
        self.name = name
        self.color = color
        self.icon = icon
        self.isDefault = isDefault
        self.createdAt = Date()
        self.habits = []
    }
}
// MARK: - Habit Goal (New)
@Model final class HabitGoal {
    var id: UUID
    var targetCount: Int // e.g., 30 days, 5 times per week
    var targetPeriod: String // "daily", "weekly", "monthly"
    var currentProgress: Int
    var startDate: Date
    var endDate: Date?
    var isAchieved: Bool
    var createdAt: Date
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        targetCount: Int,
        targetPeriod: String = "daily",
        startDate: Date = Date(),
        endDate: Date? = nil,
        habit: Habit? = nil
    ) {
        self.id = id
        self.targetCount = targetCount
        self.targetPeriod = targetPeriod
        self.currentProgress = 0
        self.startDate = startDate
        self.endDate = endDate
        self.isAchieved = false
        self.habit = habit
        self.createdAt = Date()
    }
    
    var progressPercentage: Double {
        guard targetCount > 0 else { return 0 }
        return min(Double(currentProgress) / Double(targetCount), 1.0)
    }
    
     
}
 
