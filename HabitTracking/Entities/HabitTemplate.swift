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
    var id: UUID = UUID()
    var name: String = ""
    var desc: String? = nil
    var category: HabitCategory = HabitCategory.other
    var frequency: HabitFrequency = HabitFrequency.daily
    var type: HabitType = HabitType.boolean
    var targetValue: Int = 1
    var unit: String? = nil
    var icon: String = "checkmark.circle.fill"
    var colorHex: String = "#007AFF"
    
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


