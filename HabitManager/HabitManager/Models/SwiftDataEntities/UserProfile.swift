//
//  UserProfile.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftUI
import SwiftData


@Model
final class UserProfile {
    var id: UUID
    var name: String?
    var profileImageData: Data?
    var timeZone: String
    var weekStartsOn: WeekDay
    var defaultReminderTime: Date?
    var notificationsEnabled: Bool
    var darkModeEnabled: Bool
    var streakResetTime: Date // Time when daily streaks reset
    var createdAt: Date
    var updatedAt: Date
    
    // Statistics
    var totalHabitsCreated: Int
    var totalCompletions: Int
    var longestOverallStreak: Int
    var favoriteCategory: HabitCategory?
    
    init() {
        self.id = UUID()
        self.name = nil
        self.profileImageData = nil
        self.timeZone = TimeZone.current.identifier
        self.weekStartsOn = .monday
        self.defaultReminderTime = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())
        self.notificationsEnabled = true
        self.darkModeEnabled = false
        self.streakResetTime = Calendar.current.date(bySettingHour: 0, minute: 0, second: 0, of: Date()) ?? Date()
        self.createdAt = Date()
        self.updatedAt = Date()
        self.totalHabitsCreated = 0
        self.totalCompletions = 0
        self.longestOverallStreak = 0
        self.favoriteCategory = nil
    }
}


extension UserProfile {
    var profileImage: Image? {
        guard let data = profileImageData,
              let uiImage = UIImage(data: data) else {
            return nil
        }
        return Image(uiImage: uiImage)
    }
    
    var currentTimeZone: TimeZone {
        TimeZone(identifier: timeZone) ?? TimeZone.current
    }
    
    func updateStatistics(from habits: [Habit]) {
        totalHabitsCreated = habits.count
        totalCompletions = habits.reduce(0) { $0 + $1.totalCompletions }
        longestOverallStreak = habits.map { $0.longestStreak }.max() ?? 0
        
        // Calculate favorite category
        let categoryCount = Dictionary(grouping: habits, by: { $0.category })
            .mapValues { $0.count }
        favoriteCategory = categoryCount.max(by: { $0.value < $1.value })?.key
        
        updatedAt = Date()
    }
}
