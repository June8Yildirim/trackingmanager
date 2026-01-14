//
//  Team.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Team {
    var id: UUID = UUID()
    var name: String = ""
    var desc: String? = nil
    var colorHex: String = "#007AFF"
    var icon: String = "person.3.fill"
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    // Relationships
    @Relationship(deleteRule: .cascade, inverse: \SharedHabitParticipant.team)
    var participants: [SharedHabitParticipant]? = []
    
    @Relationship(deleteRule: .cascade, inverse: \TeamInvitation.team)
    var invitations: [TeamInvitation]? = []
    
    init(
        name: String,
        description: String? = nil,
        colorHex: String = "#007AFF",
        icon: String = "person.3.fill"
    ) {
        self.id = UUID()
        self.name = name
        self.desc = description
        self.colorHex = colorHex
        self.icon = icon
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

extension Team {
    var swiftUIColor: Color {
        Color(hex: colorHex)
    }
}
