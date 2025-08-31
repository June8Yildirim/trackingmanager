//
//  ScheduleHabit.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//
//

import Foundation
import SwiftData



// MARK: - Schedule Habit
@Model final class ScheduleHabit {
    var id: UUID
    var scheduledTime: Date
    var isActive: Bool
    var startDate: Date
    var endDate: Date?
    var createdAt: Date
    var updatedAt: Date?
    var timeOfDay: TimeOfDays
    var selectedDays: [String]
    var isFlexible: Bool // Allow completion within a time window
    var flexibilityWindow: TimeInterval? // Hours before/after scheduled time
    
    @Relationship(deleteRule: .nullify)
    var habit: Habit?
    
    init(
        id: UUID = UUID(),
        scheduledTime: Date,
        isActive: Bool = true,
        startDate: Date = Date(),
        endDate: Date? = nil,
        timeOfDay: TimeOfDays = .all,
        selectedDays: [String] = [],
        isFlexible: Bool = false,
        flexibilityWindow: TimeInterval? = nil,
        habit: Habit? = nil
    ) {
        self.id = id
        self.scheduledTime = scheduledTime
        self.isActive = isActive
        self.startDate = startDate
        self.endDate = endDate
        self.timeOfDay = timeOfDay
        self.selectedDays = selectedDays
        self.isFlexible = isFlexible
        self.flexibilityWindow = flexibilityWindow
        self.habit = habit
        self.createdAt = Date()
        self.updatedAt = nil
    }
    
    func isScheduledFor(date: Date) -> Bool {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        
        // Convert Calendar weekday (1=Sunday) to our Weekday enum
        let weekdayMap: [Int: Weekdays] = [
            1: .sunday, 2: .monday, 3: .tuesday, 4: .wednesday,
            5: .thursday, 6: .friday, 7: .saturday
        ]
        
        guard let dayOfWeek = weekdayMap[weekday] else { return false }
        return selectedDays.contains(dayOfWeek.name)
    }
}


//@Model final class ScheduleHabit {
//    var id: UUID
//    var occurrenceTime: Date  // Time of day (e.g., 7:00 AM)
//    var isActive: Bool
//    var startDate: Date
//    var endDate: Date?
//    var createdAt: Date?
//    var updatedAt: Date?  // Made non-optional for consistency
//    var timeOfDay: String  // "morning", "afternoon", "evening"
//    var habit: Habit?
//    var selectedDays: [String]  // ["monday", "thursday"]
//
//    init(
//        id: UUID = UUID(),
//        occurrenceTime: Date,
//        isActive: Bool = false,
//        createdAt: Date? = Date(),
//        updatedAt: Date? = Date(),  // Now non-optional
//        timeOfDay: String,  // Renamed parameter to match property
//        selectedDays: [String],
//        startDate: Date = Date(),
//        endDate: Date?,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.occurrenceTime = occurrenceTime
//        self.isActive = isActive
//        self.createdAt = createdAt
//        self.updatedAt = updatedAt
//        self.timeOfDay = timeOfDay  // Fixed: use timeOfDay instead of dayPart
//        self.selectedDays = selectedDays
//        self.habit = habit
//        self.startDate = startDate
//        self.endDate = endDate
//    }
//
//    // Helper to check if scheduled for a specific day
//    func isScheduled(for day: String) -> Bool {
//        selectedDays.contains(day.lowercased())
//    }
//
//    // Helper to check if scheduled for today
//    var isScheduledToday: Bool {
//        let today = Calendar.current.component(.weekday, from: Date())
//        let todayName = DateFormatter().weekdaySymbols[today - 1].lowercased()
//        return isScheduled(for: todayName)
//    }
//
//    // Computed property for Set conversion
//    var selectedDaysSet: Set<String> {
//        get { Set(selectedDays) }
//        set { selectedDays = Array(newValue) }
//    }
//
//    // Helper to get next scheduled occurrence
//    func nextOccurrence() -> Date? {
//        guard isScheduledToday else { return nil }
//
//        let calendar = Calendar.current
//        var components = calendar.dateComponents(
//            [.year, .month, .day],
//            from: Date()
//        )
//        let timeComponents = calendar.dateComponents(
//            [.hour, .minute],
//            from: occurrenceTime
//        )
//
//        components.hour = timeComponents.hour
//        components.minute = timeComponents.minute
//
//        return calendar.date(from: components)
//    }
//    //   // Computed properties
//
//    // Computed properties
//      var daysLeft: Int {
//          guard let endDate = endDate else { return Int.max } // No end date = infinite days
//          let components = Calendar.current.dateComponents([.day], from: Date(), to: endDate)
//          return components.day ?? 0
//      }
//      
//      var isOverdue: Bool {
//          daysLeft < 0
//      }
//      
//      var isActiveAndNotOverdue: Bool {
//          isActive && !isOverdue
//      }
//  
//}

 
