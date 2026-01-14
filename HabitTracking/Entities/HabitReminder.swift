////
////  HabitReminder.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
//import Foundation
//import SwiftData
//
//@Model
//final class HabitReminder {
//    var id: UUID
//    var time: Date
//    var isEnabled: Bool
//    var message: String?
//    
//    // Relationship
//    var habit: Habit?
//    
//    init(
//        habit: Habit? = nil,
//        time: Date = Date(),
//        isEnabled: Bool = true,
//        message: String? = nil
//    ) {
//        self.id = UUID()
//        self.habit = habit
//        self.time = time
//        self.isEnabled = isEnabled
//        self.message = message
//    }
//}
//
//
