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
    var id: UUID
    var name: String
    var color: String?
    
    init(
        name: String,
        color: String? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.color = color
    }
}


