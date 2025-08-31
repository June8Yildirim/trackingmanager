//
//  Day.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-14.
//

import SwiftUI

enum Weekdays: String, Identifiable,Codable, CaseIterable {
    case monday = "Mn"
    case tuesday = "Tu"
    case wednesday = "We"
    case thursday = "Th"
    case friday  = "Fr"
    case saturday = "Sa"
    case sunday = "Sn"
    
    
    var name :String {self.rawValue}
    var id: String {
        self.rawValue
    }
}

enum TimeOfDays: String, CaseIterable, Codable, Identifiable {
    case all
    case morning
    case afternoon
    case evening
    case night

    var id: String { name }

    var name: String {
        switch self {
            case .all:
            return "All"
        case .morning:
            return "Morning"
        case .afternoon:
            return "Afternoon"
        case .evening:
            return "Evening"
        case .night:
            return "Night"
        }
    }
}
