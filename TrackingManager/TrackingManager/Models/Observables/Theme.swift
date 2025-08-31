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
    }

     
}
