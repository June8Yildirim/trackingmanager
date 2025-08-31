//
//  HabitTemplate.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftUI
import SwiftData



@Model
final class HabitTemplate {
    var id: UUID
    var name: String
    var habitDescription: String?
    var category: HabitCategory
    var frequency: HabitFrequency
    var type: HabitType
    var targetValue: Int
    var unit: String?
    var icon: String
    var colorHex: String
    var isPublic: Bool
    var usageCount: Int
    var createdAt: Date
    
    init(
        name: String,
        habitDescription: String? = nil,
        category: HabitCategory = .other,
        frequency: HabitFrequency = .daily,
        type: HabitType = .boolean,
        targetValue: Int = 1,
        unit: String? = nil,
        icon: String = "checkmark.circle.fill",
        colorHex: String = "#007AFF",
        isPublic: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.habitDescription = habitDescription
        self.category = category
        self.frequency = frequency
        self.type = type
        self.targetValue = targetValue
        self.unit = unit
        self.icon = icon
        self.colorHex = colorHex
        self.isPublic = isPublic
        self.usageCount = 0
        self.createdAt = Date()
    }
}
