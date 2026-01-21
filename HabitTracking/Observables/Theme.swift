//
//  Theme.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-15.
//

//
//  Untitled.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-08.
//

import SwiftUI

@Observable class Theme {
//    @Environment(\.colorScheme ) private var colorScheme
    var currentScheme  = ColorScheme.dark
    var dark: ColorScheme = .dark
    var light: ColorScheme = .light
   
    init(scheme: ColorScheme = .dark ) {
        self.currentScheme = scheme
    }
 
    func applyScheme(scheme: ColorScheme) {
        currentScheme = scheme
        UserDefaultsManager.shared.saveTheme(currentScheme == .dark ? "dark" : "light")
        
        print("Scheme applied")
    }
}
