//
//  TeamInvitation.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData

@Model
final class TeamInvitation {
    var id: UUID = UUID()
    var invitationCode: String = "" // Unique code for sharing
    var teamId: UUID = UUID()
    var invitedByUserId: UUID? = nil // User who created the invitation
    var invitedByUserName: String? = nil
    var invitedUserEmail: String? = nil // Optional: specific email invitation
    var status: InvitationStatus = InvitationStatus.pending
    var createdAt: Date = Date()
    var expiresAt: Date? = nil // Optional expiration date
    var acceptedAt: Date? = nil
    
    // Relationships
    var team: Team? = nil
    
    init(
        invitationCode: String,
        teamId: UUID,
        invitedByUserId: UUID? = nil,
        invitedByUserName: String? = nil,
        invitedUserEmail: String? = nil,
        expiresAt: Date? = nil,
        team: Team? = nil
    ) {
        self.id = UUID()
        self.invitationCode = invitationCode
        self.teamId = teamId
        self.invitedByUserId = invitedByUserId
        self.invitedByUserName = invitedByUserName
        self.invitedUserEmail = invitedUserEmail
        self.status = .pending
        self.createdAt = Date()
        self.expiresAt = expiresAt
        self.team = team
    }
    
    // Generate a unique invitation code
    static func generateInvitationCode() -> String {
        // Generate a 6-character alphanumeric code
        let characters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" // Excluding confusing characters
        return String((0..<6).map { _ in characters.randomElement()! })
    }
    
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
    
    var isValid: Bool {
        status == .pending && !isExpired
    }
}

enum InvitationStatus: String, Codable {
    case pending = "pending"
    case accepted = "accepted"
    case declined = "declined"
    case expired = "expired"
    case cancelled = "cancelsetupled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .accepted: return "Accepted"
        case .declined: return "Declined"
        case .expired: return "Expired"
        case .cancelled: return "Cancelled"
        }
    }
}
