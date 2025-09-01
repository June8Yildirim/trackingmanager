//
//  TabBarItem.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//


import SwiftUI

enum TabBarItem: String, CaseIterable {
    case home
    case report
    case mood
//    case profile
    case signin
    case signup

    var systemImage: String {
        switch self {
        case .home:
            return "house.fill"
        case .report:
            return "arrow.triangle.merge"
        case .mood:
            return "face.dashed.fill"
//        case .profile:
//            return "person.circle.fill"
        case .signin:
            return "person.circle.fill"
        case .signup:
            return "person.crop.circle.badge.plus"

        }
    }
    var name: String {
        switch self {
        case .home: "Home"
        case .report: "Report"
        case .mood: "Mood"
//        case .profile: "Profile"
        case .signin: "Sign In"
        case .signup: "Sign Up"
        }

    }
}
