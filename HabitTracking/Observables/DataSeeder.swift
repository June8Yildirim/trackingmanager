//
//  DataSeeder.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-02.
//

import SwiftData
import Foundation

class DataSeeder {
    static let shared = DataSeeder()
    private let sampleDataKey = "hasLoadedSampleData_v4"
    
    // MARK: - For Running App
    
    func loadSampleDataIfNeeded(context: ModelContext) {
      //  #if DEBUG || targetEnvironment(simulator)
        let defaults = UserDefaults.standard
        
        // Skip if already loaded
        guard !defaults.bool(forKey: sampleDataKey) else {
            print("📱 Sample data already loaded")
            return
        }
        
        // Check if database already has data
        do {
            let habitCount = try context.fetchCount(FetchDescriptor<Habit>())
            if habitCount > 0 {
                print("📱 Database already has \(habitCount) habits, skipping sample data")
                defaults.set(true, forKey: sampleDataKey)
                return
            }
        } catch {
            print("📱 Failed to check existing habits: \(error)")
        }
        
        // Load sample data
        print("📱 Loading sample data...")
        loadSampleData(into: context)
        defaults.set(true, forKey: sampleDataKey)
        //#endif
    }
    
    // MARK: - For SwiftUI Previews
    
    /// Creates a ModelContainer with sample data for SwiftUI Previews
    @MainActor
    static func previewContainer() -> ModelContainer {
        let schema = Schema([
            Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
//            HabitSkipping.self,
//            HabitReminder.self,
//            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
            Team.self,
            SharedHabitParticipant.self,
            TeamInvitation.self,
        ])
        
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )
        
        do {
            let container = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
            
            let context = container.mainContext
            DataSeeder.shared.loadSampleData(into: context)
            
            return container
        } catch {
            fatalError("Failed to create preview container: \(error)")
        }
    }
    
    // MARK: - Core Data Loading Logic
    
    private func loadSampleData(into context: ModelContext) {
        let calendar = Calendar.current
        let now = Date()
        
        // Generate sample habits
        let sampleHabits = Habit.sampleHabits
        
        for var habit in sampleHabits {
            habit.status = .active
            context.insert(habit)
            
            // Generate some completions for the past month
            let daysToGenerate = min(30, Int(now.timeIntervalSince(habit.startDate) / (24 * 60 * 60)))
            
            for dayOffset in 0..<daysToGenerate {
                let date = calendar.date(byAdding: .day, value: -dayOffset, to: now)!
                let dayStart = calendar.startOfDay(for: date)
                
                // Randomly complete habits (70% completion rate)
                if Bool.random() && Float.random(in: 0...1) < 0.7 {
                    let completion = HabitCompletion(
                        habit: habit,
                        date: dayStart,
                        value: habit.targetValue,
                        status: .completed
                    )
                    context.insert(completion)
                }
            }
        }
        
        // Generate sample moods for the past month
        let moodTypes: [MoodType] = [.happy, .content, .neutral, .tired, .anxious, .sad, .productive, .relaxed, .grateful, .excited]
        
        for dayOffset in 0..<30 {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: now)!
            let dayStart = calendar.startOfDay(for: date)
            
            // 80% chance of having a mood entry
            if Float.random(in: 0...1) < 0.8 {
                let moodType = moodTypes.randomElement() ?? .neutral
                let mood = Mood(date: dayStart, moodType: moodType, note: nil)
                context.insert(mood)
            }
        }
        
        // Generate sample teams and shared habits
        let sampleTeams = [
            Team(name: "Fitness Warriors", description: "Daily exercise and wellness", colorHex: "#FF6B6B", icon: "figure.run"),
            Team(name: "Morning Routines", description: "Start your day right", colorHex: "#4ECDC4", icon: "sun.max.fill"),
            Team(name: "Study Group", description: "Learning together", colorHex: "#45B7D1", icon: "book.fill")
        ]
        
        for team in sampleTeams {
            context.insert(team)
        }
        
        // Create shared habits for teams
        let sharedHabits = [
            Habit(
                name: "Daily Workout",
                habitDescription: "Team fitness challenge - 30 minutes daily",
                category: .fitness,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#FF6B6B",
                icon: "figure.strengthtraining.traditional",
                startDate: calendar.date(byAdding: .day, value: -14, to: now)!
            ),
            Habit(
                name: "Morning Meditation",
                habitDescription: "Team mindfulness practice",
                category: .mindfulness,
                frequency: .daily,
                type: .boolean,
                targetValue: 1,
                unit: nil,
                colorHex: "#4ECDC4",
                icon: "leaf.fill",
                startDate: calendar.date(byAdding: .day, value: -10, to: now)!
            ),
            Habit(
                name: "Study Session",
                habitDescription: "Group learning hours",
                category: .learning,
                frequency: .daily,
                type: .periodic,
                targetValue: 2,
                unit: "hours",
                colorHex: "#45B7D1",
                icon: "book.fill",
                startDate: calendar.date(byAdding: .day, value: -7, to: now)!
            )
        ]
        
        // Associate shared habits with teams and create participants
        for (index, var sharedHabit) in sharedHabits.enumerated() {
            let team = sampleTeams[index]
            sharedHabit.isShared = true
            sharedHabit.teamId = team.id
            sharedHabit.sharedHabitId = UUID()
            context.insert(sharedHabit)
            
            // Create sample participants for each shared habit
            let participantNames = ["Alice", "Bob", "Charlie"]
            for (participantIndex, participantName) in participantNames.enumerated() {
                let participant = SharedHabitParticipant(
                    userId: UUID(),
                    userName: participantName,
                    userEmail: "\(participantName.lowercased())@example.com",
                    role: participantIndex == 0 ? .owner : .member,
                    habit: sharedHabit,
                    team: team
                )
                context.insert(participant)
            }
            
            // Generate completions for shared habits
            let daysToGenerate = min(14, Int(now.timeIntervalSince(sharedHabit.startDate) / (24 * 60 * 60)))
            for dayOffset in 0..<daysToGenerate {
                let date = calendar.date(byAdding: .day, value: -dayOffset, to: now)!
                let dayStart = calendar.startOfDay(for: date)
                
                // 75% completion rate for shared habits
                if Float.random(in: 0...1) < 0.75 {
                    let completion = HabitCompletion(
                        habit: sharedHabit,
                        date: dayStart,
                        value: sharedHabit.targetValue,
                        status: .completed
                    )
                    context.insert(completion)
                }
            }
        }
        
        do {
            try context.save()
            print("✅ Sample data loaded successfully!")
        } catch {
            print("❌ Failed to save sample data: \(error)")
        }
    }
    
    // MARK: - Debug/Utility Methods
    
    func resetSampleDataFlag() {
        #if DEBUG || targetEnvironment(simulator)
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: sampleDataKey)
        print("📱 Sample data flag reset. New sample data will load on next launch.")
        #endif
    }
    
    func clearAllData(context: ModelContext) {
        print("⚠️ Clearing all database data...")
        
        let types: [any PersistentModel.Type] = [
            Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
//            HabitSkipping.self,
//            HabitReminder.self,
//            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
            Team.self,
            SharedHabitParticipant.self,
            TeamInvitation.self,
        ]
        
        for type in types {
            do {
                try context.delete(model: type)
                print("Cleared \(type)")
            } catch {
                print("Failed to clear \(type): \(error)")
            }
        }
        
        do {
            try context.save()
            print("✅ Database cleared successfully")
        } catch {
            print("❌ Failed to save after clearing: \(error)")
        }
        
        resetSampleDataFlag()
    }
}
