//
//  UserProfile.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String?
    var email: String?
    var createdAt: Date
    var updatedAt: Date
    
    init(
        name: String? = nil,
        email: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}


