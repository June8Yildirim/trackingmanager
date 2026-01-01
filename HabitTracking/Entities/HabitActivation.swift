//
//  HabitActivation.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData
import SwiftUI

enum ActivationStatus: String, Codable {
    case activated = "activated"
    case deactivated = "deactivated"
    
    var displayName: String {
        switch self {
        case .activated: return "Activated"
        case .deactivated: return "Deactivated"
        }
    }
}

@Model
final class HabitActivation {
    var id: UUID
    var date: Date
    var status: ActivationStatus
    
    // Relationship
    var habit: Habit?
    
    init(
        habit: Habit? = nil,
        date: Date = Date(),
        status: ActivationStatus = .activated
    ) {
        self.id = UUID()
        self.habit = habit
        self.date = date
        self.status = status
    }
}


