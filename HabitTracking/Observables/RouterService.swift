//
//  RouterService.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-14.
//

import SwiftUI

// 1. Define your routes
enum AppRoute: Hashable {
    case allHabits
    case home
    case mood
    case settings
    case reports
    case team
    case profile 
}

// 2. Fix the AppRouter - REMOVE 'private' from 'path'
@Observable
class AppRouter {
    // ❌ Wrong: private var path = NavigationPath()
    // ✅ Correct: Make it accessible
    var path = NavigationPath()
    var presentedSheet: AppRoute?
    
    func navigate(to route: AppRoute) {
        path.append(route)
    }
    
    func presentSheet(_ route: AppRoute) {
        presentedSheet = route
    }
    
    func dismissSheet() {
        presentedSheet = nil
    }
    
    func popToRoot() {
        // Reset the path
        path = NavigationPath()
    }
}
