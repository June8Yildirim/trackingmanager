//
//  Theme.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-08.
//

// Enum to define the available color schemes
import SwiftUI

enum ThemeType: String, CaseIterable, Identifiable {
    case blue
    case light
    var name: String { rawValue.capitalized }

    var id: String { self.name }
}

enum categoryProcess {
    case add
    case edit
}

 
enum errorMessageAddingBudget: String, Identifiable, CaseIterable {
    case titleNameMustValid
    case amountShouldBeGreaterThanZero
    case categoryShouldBeSelected

    var name: String { self.rawValue }
    var id: String { self.rawValue }

    var message: String {
        switch self {
        case .titleNameMustValid:
            return "Please enter a name"
        case .amountShouldBeGreaterThanZero:
            return "Please enter a valid amount"
        case .categoryShouldBeSelected:
            return "Please select a category"
        }
    }
}
