////
////  attempt1.swift
////  TrackingManager
////
////  Created by Cuneyt Yildirim on 2025-08-30.
////
//
//import Foundation
//import SwiftData
//
//@Model final class Habit {
//    var id: UUID
//    var title: String
//    var icon: String
//    var type: String
//    var note: String?
//    var color: String
//    var isActive: Bool
//    var totalTasks: Int16? = 0
//    var startDate: Date
//    var endDate: Date?
//    var createdAt: Date = Date()
//    var updatedAt: Date?
//    var repeatFrequency: String?
//    var category: String?
//    var priority: String?
//    var isAllDay: Bool
//    
//    // Relationships
//    @Relationship(inverse: \ReminderHabit.habit)
//    var reminder: ReminderHabit?
//    
//    @Relationship(inverse: \ScheduleHabit.habit)
//    var schedule: ScheduleHabit?
//    
//    @Relationship(inverse: \CompletedHabit.habit)
//    var completedHabits: [CompletedHabit]?
//    
//    @Relationship(inverse: \SkippedHabit.habit)
//    var skippedHabits: [SkippedHabit]?
//    
//    @Relationship(inverse: \DailyHabitStatus.habit)
//    var dailyStatuses: [DailyHabitStatus]?
//    
//    init(
//        id: UUID = UUID(),
//        title: String,
//        icon: String,
//        type: String,
//        note: String? = nil,
//        color: String,
//        isActive: Bool = true,
//        totalTasks: Int16? = 0,
//        startDate: Date,
//        endDate: Date? = nil,
//        repeatFrequency: String? = nil,
//        category: String? = nil,
//        priority: String? = nil,
//        isAllDay: Bool = false
//    ) {
//        self.id = id
//        self.title = title
//        self.icon = icon
//        self.type = type
//        self.note = note
//        self.color = color
//        self.isActive = isActive
//        self.totalTasks = totalTasks
//        self.startDate = startDate
//        self.endDate = endDate
//        self.createdAt = Date()
//        self.repeatFrequency = repeatFrequency
//        self.category = category
//        self.priority = priority
//        self.isAllDay = isAllDay
//    }
//}
//
//// IMPROVED: Daily habit status tracking
//@Model final class DailyHabitStatus {
//    var id: UUID
//    var date: Date
//    var status: HabitStatus
//    var createdAt: Date
//    var updatedAt: Date?
//    
//    // Relationship
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        date: Date,
//        status: HabitStatus,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.date = date
//        self.status = status
//        self.habit = habit
//        self.createdAt = Date()
//    }
//}
//
//// Status enum for better type safety
//enum HabitStatus: String, CaseIterable, Codable {
//    case scheduled = "scheduled"
//    case active = "active"
//    case completed = "completed"
//    case skipped = "skipped"
//    case paused = "paused"
//}
//
//@Model final class CompletedHabit {
//    var id: UUID
//    var completedDate: Date
//    var completedAt: Date
//    var notes: String?
//    var createdAt: Date = Date()
//    
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        completedDate: Date,
//        completedAt: Date = Date(),
//        notes: String? = nil,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.completedDate = completedDate
//        self.completedAt = completedAt
//        self.notes = notes
//        self.habit = habit
//    }
//}
//
//@Model final class SkippedHabit {
//    var id: UUID
//    var skippedDate: Date
//    var reason: String?
//    var createdAt: Date = Date()
//    
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        skippedDate: Date,
//        reason: String? = nil,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.skippedDate = skippedDate
//        self.reason = reason
//        self.habit = habit
//    }
//}
//
//@Model final class ReminderHabit {
//    var id: UUID
//    var time: Date
//    var isEnabled: Bool
//    var createdAt: Date = Date()
//    
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        time: Date,
//        isEnabled: Bool = true,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.time = time
//        self.isEnabled = isEnabled
//        self.habit = habit
//    }
//}
//
//@Model final class ScheduleHabit {
//    var id: UUID
//    var scheduledDays: [String] // ["monday", "tuesday", etc.]
//    var scheduledTime: Date?
//    var createdAt: Date = Date()
//    
//    @Relationship(deleteRule: .nullify)
//    var habit: Habit?
//    
//    init(
//        id: UUID = UUID(),
//        scheduledDays: [String] = [],
//        scheduledTime: Date? = nil,
//        habit: Habit? = nil
//    ) {
//        self.id = id
//        self.scheduledDays = scheduledDays
//        self.scheduledTime = scheduledTime
//        self.habit = habit
//    }
//}
//
//// IMPROVED: Service class for managing daily habit states
//class HabitStatusManager {
//    
//    // Get today's status for a specific habit
//    static func getTodayStatus(for habit: Habit, context: ModelContext) -> HabitStatus {
//        let today = Calendar.current.startOfDay(for: Date())
//        
//        let predicate = #Predicate<DailyHabitStatus> { status in
//            status.habit?.id == habit.id && status.date == today
//        }
//        
//        let descriptor = FetchDescriptor<DailyHabitStatus>(predicate: predicate)
//        
//        do {
//            let statuses = try context.fetch(descriptor)
//            return statuses.first?.status ?? .scheduled
//        } catch {
//            print("Error fetching today's status: \(error)")
//            return .scheduled
//        }
//    }
//    
//    // Update habit status for today
//    static func updateTodayStatus(for habit: Habit, to status: HabitStatus, context: ModelContext) {
//        let today = Calendar.current.startOfDay(for: Date())
//        
//        // Check if status already exists for today
//        let predicate = #Predicate<DailyHabitStatus> { dailyStatus in
//            dailyStatus.habit?.id == habit.id && dailyStatus.date == today
//        }
//        
//        let descriptor = FetchDescriptor<DailyHabitStatus>(predicate: predicate)
//        
//        do {
//            let existingStatuses = try context.fetch(descriptor)
//            
//            if let existingStatus = existingStatuses.first {
//                // Update existing status
//                existingStatus.status = status
//                existingStatus.updatedAt = Date()
//            } else {
//                // Create new status
//                let newStatus = DailyHabitStatus(date: today, status: status, habit: habit)
//                context.insert(newStatus)
//            }
//            
//            // Handle side effects based on status
//            switch status {
//            case .completed:
//                createCompletedRecord(for: habit, context: context)
//            case .skipped:
//                createSkippedRecord(for: habit, context: context)
//            default:
//                break
//            }
//            
//            try context.save()
//        } catch {
//            print("Error updating habit status: \(error)")
//        }
//    }
//    
//    // Get all active habits for today
//    static func getActiveHabitsForToday(context: ModelContext) -> [Habit] {
//        let today = Calendar.current.startOfDay(for: Date())
//        
//        let predicate = #Predicate<DailyHabitStatus> { status in
//            status.date == today && status.status == HabitStatus.active
//        }
//        
//        let descriptor = FetchDescriptor<DailyHabitStatus>(predicate: predicate)
//        
//        do {
//            let activeStatuses = try context.fetch(descriptor)
//            return activeStatuses.compactMap { $0.habit }
//        } catch {
//            print("Error fetching active habits: \(error)")
//            return []
//        }
//    }
//    
//    // Get all scheduled habits for today that should be activated
//    static func getScheduledHabitsForToday(context: ModelContext) -> [Habit] {
//        let today = Date()
//        let dayName = DateFormatter().string(from: today).lowercased()
//        
//        // Get all habits that should be scheduled for today
//        let habitPredicate = #Predicate<Habit> { habit in
//            habit.isActive == true &&
//            habit.startDate <= today &&
//            (habit.endDate == nil || habit.endDate! >= today)
//        }
//        
//        let habitDescriptor = FetchDescriptor<Habit>(predicate: habitPredicate)
//        
//        do {
//            let allHabits = try context.fetch(habitDescriptor)
//            
//            // Filter habits that are scheduled for today
//            let scheduledToday = allHabits.filter { habit in
//                guard let schedule = habit.schedule else { return false }
//                return schedule.scheduledDays.contains(dayName)
//            }
//            
//            // Filter out habits that already have a status for today
//            let todayStart = Calendar.current.startOfDay(for: today)
//            return scheduledToday.filter { habit in
//                let statusPredicate = #Predicate<DailyHabitStatus> { status in
//                    status.habit?.id == habit.id && status.date == todayStart
//                }
//                let statusDescriptor = FetchDescriptor<DailyHabitStatus>(predicate: statusPredicate)
//                
//                do {
//                    let existingStatuses = try context.fetch(statusDescriptor)
//                    return existingStatuses.isEmpty
//                } catch {
//                    return true // If error, assume no status exists
//                }
//            }
//        } catch {
//            print("Error fetching scheduled habits: \(error)")
//            return []
//        }
//    }
//    
//    private static func createCompletedRecord(for habit: Habit, context: ModelContext) {
//        let completed = CompletedHabit(
//            completedDate: Calendar.current.startOfDay(for: Date()),
//            habit: habit
//        )
//        context.insert(completed)
//    }
//    
//    private static func createSkippedRecord(for habit: Habit, context: ModelContext) {
//        let skipped = SkippedHabit(
//            skippedDate: Calendar.current.startOfDay(for: Date()),
//            habit: habit
//        )
//        context.insert(skipped)
//    }
//}
//
//// USAGE EXAMPLE:
//// In your view or service layer:
//
///*
//// Initialize scheduled habits as active for today
//let scheduledHabits = HabitStatusManager.getScheduledHabitsForToday(context: modelContext)
//for habit in scheduledHabits {
//    HabitStatusManager.updateTodayStatus(for: habit, to: .active, context: modelContext)
//}
//
//// Get today's active habits
//let activeHabits = HabitStatusManager.getActiveHabitsForToday(context: modelContext)
//
//// Mark a habit as completed
//HabitStatusManager.updateTodayStatus(for: someHabit, to: .completed, context: modelContext)
//
//// Mark a habit as skipped
//HabitStatusManager.updateTodayStatus(for: someHabit, to: .skipped, context: modelContext)
//
//// Get today's status for a specific habit
//let todayStatus = HabitStatusManager.getTodayStatus(for: someHabit, context: modelContext)
//*/
