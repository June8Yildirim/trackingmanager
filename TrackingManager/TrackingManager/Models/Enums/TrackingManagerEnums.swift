//
//  AssignmentManagerEnums.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//

enum SamplePriority: String, Codable, CaseIterable {
    case low, medium, high, critical
}

enum SampleCategory: String, Codable, CaseIterable {
    case health, education, career, finance, personal, travel
}
 

enum HabitStatus: String, Codable, CaseIterable, Identifiable {
    case scheduled = "scheduled"
      case active = "active"
      case notActive = "notactive"
      case completed = "completed"
      case skipped = "skipped"
      case paused = "paused"

    var id: String { rawValue }

    var name: String {self.rawValue.capitalized    }
}

enum GoalPriority: String, CaseIterable,Codable,  Identifiable {
    case critical
    case high
    case medium
    case low

    var id: String { rawValue }

    var name: String {
        switch self {
        case .critical:
            return "CRITICAL"
        case .high:
            return "HIGH"
        case .medium:
            return "MEDIUM"
        case .low:
            return "LOW"

        }
    }
}

enum GoalCategory: String, CaseIterable,Codable,  Identifiable {
    case health, education, career, finance, personal, travel

    var id: String { rawValue }

    var name: String {self.rawValue.capitalized}
        
}
 
enum HabitPriority: String, CaseIterable,Codable,  Identifiable {
    case critical
    case high
    case medium
    case low

    var id: String { rawValue }

    var name: String {
        switch self {
        case .critical:
            return "CRITICAL"
        case .high:
            return "HIGH"
        case .medium:
            return "MEDIUM"
        case .low:
            return "LOW"

        }
    }
}
 
 

enum HabitType: String, Identifiable,Codable,  CaseIterable {
    case regular = "Regular Habit"
    case oneTime = "One-Time Task"
    var name: String { self.rawValue }
    var id: String {
        self.rawValue
    }
}

enum RepeatingFrequency: String, Codable, Identifiable, CaseIterable {
    case weekly, monthly, yearly, daily
    // Custom allCases to exclude specific cases
      static var newHabitCases: [RepeatingFrequency] {
          return [.weekly, .monthly, .daily] // exclude daily
      }
    var name: String { self.rawValue }
    var id: String {
        self.rawValue
    }
}
 
