//
//  SharedHabitParticipant.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData

@Model
final class SharedHabitParticipant {
    var id: UUID = UUID()
    var userId: UUID = UUID() // Reference to user (for now using UUID, could be email/identifier)
    var userName: String? = nil
    var userEmail: String? = nil
    var role: ParticipantRole = ParticipantRole.member
    var joinedAt: Date = Date()
    var lastActiveAt: Date? = nil
    
    // Relationships
    var habit: Habit? = nil
    var team: Team? = nil
    
    init(
        userId: UUID = UUID(),
        userName: String? = nil,
        userEmail: String? = nil,
        role: ParticipantRole = .member,
        habit: Habit? = nil,
        team: Team? = nil
    ) {
        self.id = UUID()
        self.userId = userId
        self.userName = userName
        self.userEmail = userEmail
        self.role = role
        self.habit = habit
        self.team = team
        self.joinedAt = Date()
        self.lastActiveAt = nil
    }
}

enum ParticipantRole: String, Codable {
    case owner = "owner"
    case admin = "admin"
    case member = "member"
    
    var displayName: String {
        switch self {
        case .owner: return "Owner"
        case .admin: return "Admin"
        case .member: return "Member"
        }
    }
}
