//
//  HabitTag.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData

@Model
final class HabitTag {
    var id: UUID = UUID()
    var name: String = ""
    var color: String? = nil
    
    init(
        name: String,
        color: String? = nil
    ) {
        self.name = name
        self.color = color
    }
}

