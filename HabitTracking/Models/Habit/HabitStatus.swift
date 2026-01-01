//
//  HabitStatus.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
import SwiftData
import SwiftUI

enum HabitStatus: String, CaseIterable, Codable {
    case disactive = "disActive"
    case active = "active"
    case paused = "paused"
    case completed = "completed"
    case archived = "archived"

    var displayName: String {
        switch self {
        case .disactive: return "DisActive"
        case .active: return "Active"
        case .paused: return "Paused"
        case .completed: return "Completed"
        case .archived: return "Archived"
        }
    }

    var color: Color {
        switch self {
        case .active: return .green
        case .paused: return .orange
        case .completed: return .blue
        case .archived: return .purple
        case .disactive: return .gray
        }
    }
}
