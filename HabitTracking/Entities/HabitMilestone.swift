////
////  HabitMilestone.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
//import Foundation
//import SwiftData
//
//@Model
//final class HabitMilestone {
//    var id: UUID
//    var title: String
//    var desc: String?
//    var targetStreak: Int
//    var achievedDate: Date?
//    var isAchieved: Bool
//    
//    // Relationship
//    var habit: Habit?
//    
//    init(
//        habit: Habit? = nil,
//        title: String,
//        desc: String? = nil,
//        targetStreak: Int,
//        achievedDate: Date? = nil,
//        isAchieved: Bool = false
//    ) {
//        self.id = UUID()
//        self.habit = habit
//        self.title = title
//        self.desc = desc
//        self.targetStreak = targetStreak
//        self.achievedDate = achievedDate
//        self.isAchieved = isAchieved
//    }
//}
//
//
