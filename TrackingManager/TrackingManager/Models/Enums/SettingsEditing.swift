//
//  SettingsEditing.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-13.
//

import SwiftUI

enum SettingsEditing: String, CaseIterable, Identifiable {
    case editSubject
    case addSubject
    case deleteSubject
    case editPerson
    var name: String { rawValue }
    var id: Self { self }

}
