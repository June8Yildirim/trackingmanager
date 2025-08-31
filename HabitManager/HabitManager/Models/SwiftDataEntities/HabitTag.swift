//
//  HabitTag.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftUI
import SwiftData



@Model
final class HabitTag {
    var id: UUID
    var name: String
    var colorHex: String
    var createdAt: Date
    
    // Relationship
    var habits: [Habit]
    
    init(name: String, colorHex: String = "#007AFF") {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
        self.createdAt = Date()
        self.habits = []
    }
}
