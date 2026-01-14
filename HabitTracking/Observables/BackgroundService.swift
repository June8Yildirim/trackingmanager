////
////  BackgroundService.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2026-01-14.
////
//
//import SwiftUI
//import SwiftData
//import BackgroundTasks
//import UserNotifications
//
//@MainActor
//class BackgroundFetchService: ObservableObject {
//    private var modelContext: ModelContext?
//    
//    func setup(modelContext: ModelContext) {
//        self.modelContext = modelContext
//    }
//    
//    func performBackgroundFetch() async {
//        print("🔄 Starting background fetch...")
//        
//        // 1. Fetch due reminders
//        await checkDueReminders()
//        
//        // 2. Update streak calculations
//        await updateStreaks()
//        
//        // 3. Sync with CloudKit/Backend
//        await syncData()
//        
//        // 4. Send notifications if needed
//        await sendNotifications()
//        
//        print("✅ Background fetch completed")
//    }
//    
//    private func checkDueReminders() async {
//        guard let context = modelContext else { return }
//        
//        do {
//            let now = Date()
//            let predicate = #Predicate<HabitReminder> { reminder in
//                reminder.time <= now && reminder.isActive
//            }
//            
//            let descriptor = FetchDescriptor<HabitReminder>(predicate: predicate)
//            let dueReminders = try context.fetch(descriptor)
//            
//            if !dueReminders.isEmpty {
//                await sendReminderNotifications(for: dueReminders)
//            }
//        } catch {
//            print("❌ Error fetching reminders: \(error)")
//        }
//    }
//    
//    private func updateStreaks() async {
//        guard let context = modelContext else { return }
//        
//        do {
//            let habits = try context.fetch(FetchDescriptor<Habit>())
//            
//            for habit in habits {
//                // Update streak logic here
//                if habit.shouldResetStreak {
//                    habit.currentStreak = 0
//                }
//            }
//            
//            try context.save()
//        } catch {
//            print("❌ Error updating streaks: \(error)")
//        }
//    }
//    
//    private func syncData() async {
//        // Your CloudKit or backend sync logic
//        print("🔄 Syncing data...")
//        
//        // Simulate network request
//        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
//        
//        print("✅ Sync completed")
//    }
//    
//    private func sendReminderNotifications(for reminders: [HabitReminder]) async {
//        let center = UNUserNotificationCenter.current()
//        
//        for reminder in reminders {
//            let content = UNMutableNotificationContent()
//            content.title = "Habit Reminder"
//            content.body = "Time for: \(reminder.habit?.name ?? "your habit")"
//            content.sound = .default
//            content.categoryIdentifier = "HABIT_REMINDER"
//            
//            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
//            let request = UNNotificationRequest(
//                identifier: reminder.id.uuidString,
//                content: content,
//                trigger: trigger
//            )
//            
//            do {
//                try await center.add(request)
//                print("📬 Notification scheduled for \(reminder.habit?.name ?? "habit")")
//            } catch {
//                print("❌ Error scheduling notification: \(error)")
//            }
//        }
//    }
//    
//    private func sendNotifications() async {
//        // Check and send other notifications
//        // e.g., streak milestones, team updates, etc.
//    }
//}
