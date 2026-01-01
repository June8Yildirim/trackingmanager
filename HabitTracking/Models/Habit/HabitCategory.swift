//
//  HabitCategory.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
import SwiftUI


enum HabitCategory: String, CaseIterable, Codable {
    case health = "health"
    case fitness = "fitness"
    case productivity = "productivity"
    case learning = "learning"
    case mindfulness = "mindfulness"
    case social = "social"
    case creativity = "creativity"
    case finance = "finance"
    case other = "other"

    var displayName: String {
        switch self {
        case .health: return "Health"
        case .fitness: return "Fitness"
        case .productivity: return "Productivity"
        case .learning: return "Learning"
        case .mindfulness: return "Mindfulness"
        case .social: return "Social"
        case .creativity: return "Creativity"
        case .finance: return "Finance"
        case .other: return "Other"
        }
    }

    var icon: String {
        switch self {
        case .health: return "heart.fill"
        case .fitness: return "figure.run"
        case .productivity: return "checkmark.circle.fill"
        case .learning: return "book.fill"
        case .mindfulness: return "leaf.fill"
        case .social: return "person.2.fill"
        case .creativity: return "paintbrush.fill"
        case .finance: return "dollarsign.circle.fill"
        case .other: return "star.fill"
        }
    }

    var color: Color {
        switch self {
        case .health: return .red
        case .fitness: return .orange
        case .productivity: return .blue
        case .learning: return .purple
        case .mindfulness: return .green
        case .social: return .pink
        case .creativity: return .yellow
        case .finance: return .mint
        case .other: return .gray
        }
    }
}
