//
//  BackgroundService.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-14.
//

import SwiftUI
import SwiftData
import BackgroundTasks
import UserNotifications
import Combine

class BackgroundFetchService: ObservableObject {
    var objectWillChange = PassthroughSubject<Void, Never>()
    private var modelContainer: ModelContainer?
    
    @MainActor
    func setup(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }
    
    @MainActor
    func performBackgroundFetch() async {
        print("🔄 Starting background fetch...")
        
        guard let container = modelContainer else {
            print("❌ No model container available")
            return
        }
        
        let context = ModelContext(container)
        
        // 1. Update streak calculations for all habits
        await updateStreaks(context: context)
        
        // 2. Check for expired invitations
        await checkExpiredInvitations(context: context)
        
        // 3. Sync with CloudKit (handled automatically, but we can trigger a save)
        await syncData(context: context)
        
        print("✅ Background fetch completed")
    }
    
    @MainActor
    private func updateStreaks(context: ModelContext) async {
        do {
            let activeStatus = HabitStatus.active
            let descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate<Habit> { habit in
                    habit.status == activeStatus
                }
            )
            let habits = try context.fetch(descriptor)
            
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            
            for habit in habits {
                // Check if streak should be reset
                if let lastCompleted = habit.lastCompletedDate {
                    let lastCompletedDay = calendar.startOfDay(for: lastCompleted)
                    let daysSinceLastCompletion = calendar.dateComponents([.day], from: lastCompletedDay, to: today).day ?? 0
                    
                    // Reset streak if more than 1 day has passed for daily habits
                    // Or adjust based on frequency
                    if habit.frequency == .daily && daysSinceLastCompletion > 1 {
                        habit.currentStreak = 0
                    }
                } else {
                    // Never completed, streak is 0
                    habit.currentStreak = 0
                }
                
                // Update longest streak if current is longer
                if habit.currentStreak > habit.longestStreak {
                    habit.longestStreak = habit.currentStreak
                }
                
                habit.updatedAt = Date()
            }
            
            try context.save()
            print("✅ Updated streaks for \(habits.count) habits")
        } catch {
            print("❌ Error updating streaks: \(error)")
        }
    }
    
    @MainActor
    private func checkExpiredInvitations(context: ModelContext) async {
        do {
            let pendingStatus = InvitationStatus.pending
            let descriptor = FetchDescriptor<TeamInvitation>(
                predicate: #Predicate<TeamInvitation> { invitation in
                    invitation.status == pendingStatus
                }
            )
            let pendingInvitations = try context.fetch(descriptor)
            
            let now = Date()
            var expiredCount = 0
            
            for invitation in pendingInvitations {
                if let expiresAt = invitation.expiresAt, now > expiresAt {
                    invitation.status = .expired
                    expiredCount += 1
                }
            }
            
            if expiredCount > 0 {
                try context.save()
                print("✅ Marked \(expiredCount) invitations as expired")
            }
        } catch {
            print("❌ Error checking expired invitations: \(error)")
        }
    }
    
    @MainActor
    private func syncData(context: ModelContext) async {
        // CloudKit sync is handled automatically by SwiftData,
        // but we can trigger a save to ensure data is persisted
        do {
            try context.save()
            print("✅ Data synced")
        } catch {
            print("❌ Error syncing data: \(error)")
        }
    }
}