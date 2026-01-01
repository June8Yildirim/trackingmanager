//
//  Enums.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//


enum WeekDay: Int, CaseIterable, Codable {
    case sunday = 1
    case monday, tuesday, wednesday, thursday, friday, saturday

    var displayName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }

    var shortName: String {
        switch self {
        case .sunday: return "Sn"
        case .monday: return "Mn"
        case .tuesday: return "Tu"
        case .wednesday: return "Wd"
        case .thursday: return "Th"
        case .friday: return "Fr"
        case .saturday: return "St"
        }
    }
}
enum TimePeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
}
