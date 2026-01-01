//
//  HabitTemplate.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData

@Model
final class HabitTemplate {
    var id: UUID
    var name: String
    var desc: String?
    var category: HabitCategory
    var frequency: HabitFrequency
    var type: HabitType
    var targetValue: Int
    var unit: String?
    var icon: String
    var colorHex: String
    
    init(
        name: String,
        description: String? = nil,
        category: HabitCategory = .other,
        frequency: HabitFrequency = .daily,
        type: HabitType = .boolean,
        targetValue: Int = 1,
        unit: String? = nil,
        icon: String = "checkmark.circle.fill",
        colorHex: String = "#007AFF"
    ) {
        self.id = UUID()
        self.name = name
        self.desc = description
        self.category = category
        self.frequency = frequency
        self.type = type
        self.targetValue = targetValue
        self.unit = unit
        self.icon = icon
        self.colorHex = colorHex
    }
}


