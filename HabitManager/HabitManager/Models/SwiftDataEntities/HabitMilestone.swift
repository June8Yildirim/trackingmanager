//
//  HabitMilestone.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftUI
import SwiftData



@Model
final class HabitMilestone {
    var id: UUID
    var name: String
    var targetValue: Int
    var milestoneDescription: String?
    var isAchieved: Bool
    var achievedDate: Date?
    var reward: String?
    var createdAt: Date
    
    // Relationship
    var habit: Habit?
    
    init(
        habit: Habit,
        name: String,
        targetValue: Int,
        milestoneDescription: String? = nil,
        reward: String? = nil
    ) {
        self.id = UUID()
        self.habit = habit
        self.name = name
        self.targetValue = targetValue
        self.milestoneDescription = milestoneDescription
        self.isAchieved = false
        self.achievedDate = nil
        self.reward = reward
        self.createdAt = Date()
    }
}
