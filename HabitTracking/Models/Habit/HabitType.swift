//
//  HabitType.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//


enum HabitType: String, CaseIterable, Codable {

    case boolean = "boolean"  // Yes/No completion
    case numeric = "numeric"  // Track a number (e.g., steps, minutes)
    case duration = "duration"  // Track time spent
    case checklist = "checklist"  // multiple subtasks
    case streak = "streak"  // consecutive days
    case periodic = "periodic"  // weekly/monthly goals
    var displayName: String {
        switch self {
        case .boolean: return "Yes/No"
        case .numeric: return "Number"
        case .duration: return "Duration"
        case .checklist: return "Checklist"
        case .streak: return "Streak"
        case .periodic: return "Periodic"
        }
    }
}
