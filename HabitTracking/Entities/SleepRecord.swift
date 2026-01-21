//
//  SleepRecord.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData
import SwiftUI

enum SleepQuality: String, Codable, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    case veryPoor = "veryPoor"
    
    var displayName: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .fair: return "Fair"
        case .poor: return "Poor"
        case .veryPoor: return "Very Poor"
        }
    }
    
    var emoji: String {
        switch self {
        case .excellent: return "😴"
        case .good: return "😊"
        case .fair: return "😐"
        case .poor: return "😴"
        case .veryPoor: return "😫"
        }
    }
    
    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .orange
        case .poor: return .red
        case .veryPoor: return .purple
        }
    }
}

@Model
final class SleepRecord {
    var id: UUID = UUID()
    var date: Date = Date()
    
    // Sleep times
    var bedtime: Date? = nil
    var wakeTime: Date? = nil
    var sleepDuration: TimeInterval = 0 // in seconds
    
    // Sleep quality
    var quality: SleepQuality = SleepQuality.good
    var notes: String? = nil
    
    // Additional metrics
    var timesAwakened: Int = 0
    var deepSleepMinutes: Int? = nil
    var remSleepMinutes: Int? = nil
    var lightSleepMinutes: Int? = nil
    
    // Metadata
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    init(
        date: Date = Date(),
        bedtime: Date? = nil,
        wakeTime: Date? = nil,
        sleepDuration: TimeInterval = 0,
        quality: SleepQuality = SleepQuality.good,
        notes: String? = nil,
        timesAwakened: Int = 0,
        deepSleepMinutes: Int? = nil,
        remSleepMinutes: Int? = nil,
        lightSleepMinutes: Int? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.bedtime = bedtime
        self.wakeTime = wakeTime
        self.sleepDuration = sleepDuration
        self.quality = quality
        self.notes = notes
        self.timesAwakened = timesAwakened
        self.deepSleepMinutes = deepSleepMinutes
        self.remSleepMinutes = remSleepMinutes
        self.lightSleepMinutes = lightSleepMinutes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Computed Properties
extension SleepRecord {
    /// Calculates sleep duration from bedtime and wake time
    var calculatedDuration: TimeInterval {
        guard let bedtime = bedtime, let wakeTime = wakeTime else {
            return sleepDuration
        }
        
        // Handle case where bedtime is previous day
        let calendar = Calendar.current
        let bedtimeDate = calendar.startOfDay(for: bedtime)
        let wakeDate = calendar.startOfDay(for: wakeTime)
        
        // If wake time is before bedtime, assume it's the next day
        if wakeDate <= bedtimeDate {
            if let nextDayWake = calendar.date(byAdding: .day, value: 1, to: wakeTime) {
                return nextDayWake.timeIntervalSince(bedtime)
            }
        }
        
        return wakeTime.timeIntervalSince(bedtime)
    }
    
    /// Returns sleep duration in hours
    var durationInHours: Double {
        let duration = sleepDuration > 0 ? sleepDuration : calculatedDuration
        return duration / 3600.0
    }
    
    /// Returns formatted sleep duration string
    var formattedDuration: String {
        let hours = Int(durationInHours)
        let minutes = Int((durationInHours - Double(hours)) * 60)
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    /// Returns formatted bedtime string
    var formattedBedtime: String {
        guard let bedtime = bedtime else { return "Not set" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: bedtime)
    }
    
    /// Returns formatted wake time string
    var formattedWakeTime: String {
        guard let wakeTime = wakeTime else { return "Not set" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: wakeTime)
    }
    
    /// Checks if sleep duration meets recommended 7-9 hours
    var isOptimalDuration: Bool {
        let hours = durationInHours
        return hours >= 7.0 && hours <= 9.0
    }
}
