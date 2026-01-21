//
//  UserDefaultsManager.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-15.
//

import SwiftUI

// UserDefaults keys
enum UserDefaultsKeys: String {
    case userName = "user_name"
    case userColor = "user_color"
    case userId = "user_id"
    case theme = "dark"
}

// UserDefaults manager
class UserDefaultsManager {
    static let shared = UserDefaultsManager()
    private let defaults = UserDefaults.standard
    
    func saveUserName(_ name: String) {
        defaults.set(name, forKey: UserDefaultsKeys.userName.rawValue)
    }
    
    func saveTheme(_ theme: String) {
        defaults.set(theme, forKey: UserDefaultsKeys.theme.rawValue)
    }
    
    func saveUserColor(_ colorHex: String) {
        defaults.set(colorHex, forKey: UserDefaultsKeys.userColor.rawValue)
    }
    
    func saveUserId(_ id: String) {
        defaults.set(id, forKey: UserDefaultsKeys.userId.rawValue)
    }
    
    func getUserName() -> String? {
        return defaults.string(forKey: UserDefaultsKeys.userName.rawValue)
    }
    
    func getUserColor() -> String? {
        return defaults.string(forKey: UserDefaultsKeys.userColor.rawValue)
    }
    
    func getUserId() -> String? {
        return defaults.string(forKey: UserDefaultsKeys.userId.rawValue)
    }
    func getTheme() -> String? {
        return defaults.string(forKey: UserDefaultsKeys.theme.rawValue)
    }
    
    func clearUserData() {
        defaults.removeObject(forKey: UserDefaultsKeys.userName.rawValue)
        defaults.removeObject(forKey: UserDefaultsKeys.userColor.rawValue)
        defaults.removeObject(forKey: UserDefaultsKeys.userId.rawValue)
    }
}
