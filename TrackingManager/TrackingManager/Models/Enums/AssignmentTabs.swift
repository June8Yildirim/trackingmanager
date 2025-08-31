//
//  AssignmentTabs.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-12.
//


enum AssignmentTabs: String, CaseIterable, Identifiable {
    case byDate
    case byClass
    case byPriority
    var id: String { rawValue }

    var title: String {
        switch self {
        case .byDate: return "By Date"
        case .byClass: return "By Class"
        case .byPriority: return "By Priority"
        }
    }

}