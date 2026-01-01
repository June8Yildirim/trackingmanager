//
//  HabitCompletion.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData
import SwiftUI

enum CompletionStatus: String, Codable {
    case completed = "completed"
    case partial = "partial"
    case skipped = "skipped"
    case missed = "missed"
    
    var displayName: String {
        switch self {
        case .completed: return "Completed"
        case .partial: return "Partial"
        case .skipped: return "Skipped"
        case .missed: return "Missed"
        }
    }
    
    var color: Color {
        switch self {
        case .completed: return .green
        case .partial: return .orange
        case .skipped: return .yellow
        case .missed: return .red
        }
    }
}

@Model
final class HabitCompletion {
    var id: UUID
    var date: Date
    var value: Int
    var status: CompletionStatus
    var notes: String?
    var mood: Int? // Mood rating (1-5)
    
    // Relationship
    var habit: Habit?
    
    init(
        habit: Habit? = nil,
        date: Date = Date(),
        value: Int = 1,
        status: CompletionStatus = .completed,
        notes: String? = nil,
        mood: Int? = nil
    ) {
        self.id = UUID()
        self.habit = habit
        self.date = date
        self.value = value
        self.status = status
        self.notes = notes
        self.mood = mood
    }
}


