//
//  SampleData.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData
import SwiftUI

// Keep only the ModelContainer extension for consistency
extension ModelContainer {
    /// Creates a ModelContainer with sample data for previews
    @MainActor
    static func previewContainer() -> ModelContainer {
         DataSeeder.previewContainer()
    }
}
