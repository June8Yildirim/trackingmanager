//
//  SampleData.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftData
import SwiftUI

extension ModelContainer {
    /// Creates a ModelContainer with sample data for previews
    static func previewContainer() -> ModelContainer {
        let schema = Schema([
            Habit.self,
            HabitCompletion.self,
            HabitActivation.self,
            HabitSkipping.self,
            HabitReminder.self,
            HabitMilestone.self,
            HabitTag.self,
            Mood.self,
            EmojiItem.self,
            HabitTemplate.self,
            UserProfile.self,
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
            
            // Add sample data
            SampleDataGenerator.generateSampleData(in: container.mainContext)
            
            return container
        } catch {
            fatalError("Failed to create preview container: \(error)")
        }
    }
}

class SampleDataGenerator {
    static func generateSampleData(in context: ModelContext) {
        let calendar = Calendar.current
        let now = Date()
        
        // Create sample habits
        let sampleHabits = createSampleHabits()
        for habit in sampleHabits {
            context.insert(habit)
            
            // Add completions for the past 30 days
            for dayOffset in -30..<0 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                    // Random completion (70% chance)
                    if Bool.random() && (0...100).randomElement()! > 30 {
                        let completion = HabitCompletion(
                            habit: habit,
                            date: date,
                            value: habit.type == .boolean ? 1 : Int.random(in: habit.targetValue/2...habit.targetValue),
                            status: .completed,
                            notes: nil,
                            mood: Int.random(in: 3...5)
                        )
                        context.insert(completion)
                    }
                }
            }
            
            // Update streak
            habit.updateStreak()
        }
        
        // Create sample moods for the past 30 days
        for dayOffset in -30..<0 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                let moodType: MoodType = {
                    let rand = Int.random(in: 1...10)
                    switch rand {
                    case 1...2: return .veryHappy
                    case 3...5: return .happy
                    case 6...8: return .neutral
                    case 9: return .sad
                    default: return .verySad
                    }
                }()
                
                let mood = Mood(
                    date: date,
                    moodType: moodType,
                    note: dayOffset % 3 == 0 ? "Feeling good today!" : nil
                )
                context.insert(mood)
            }
        }
        
        // Save context
        do {
            try context.save()
        } catch {
            print("Failed to save sample data: \(error)")
        }
    }
    
    private static func createSampleHabits() -> [Habit] {
        let calendar = Calendar.current
        let now = Date()
        
        var habits: [Habit] = []
        
        // Create and configure each habit
        let habit1 = Habit(
            name: "Morning Exercise",
            habitDescription: "30 minutes of cardio",
            category: .fitness,
            frequency: .daily,
            type: .duration,
            targetValue: 30,
            unit: "minutes",
            colorHex: "#FF3B30",
            icon: "figure.run",
            startDate: calendar.date(byAdding: .day, value: -45, to: now) ?? now
        )
        habit1.status = .active
        habits.append(habit1)
        
        let habit2 = Habit(
            name: "Drink Water",
            habitDescription: "Stay hydrated",
            category: .health,
            frequency: .daily,
            type: .numeric,
            targetValue: 8,
            unit: "glasses",
            colorHex: "#007AFF",
            icon: "drop.fill",
            startDate: calendar.date(byAdding: .day, value: -60, to: now) ?? now
        )
        habit2.status = .active
        habits.append(habit2)
        
        let habit3 = Habit(
            name: "Read Daily",
            habitDescription: "Read for personal growth",
            category: .learning,
            frequency: .daily,
            type: .duration,
            targetValue: 20,
            unit: "minutes",
            colorHex: "#5856D6",
            icon: "book.fill",
            startDate: calendar.date(byAdding: .day, value: -30, to: now) ?? now
        )
        habit3.status = .active
        habits.append(habit3)
        
        let habit4 = Habit(
            name: "Meditation",
            habitDescription: "Mindfulness practice",
            category: .mindfulness,
            frequency: .daily,
            type: .boolean,
            targetValue: 1,
            unit: nil,
            colorHex: "#34C759",
            icon: "leaf.fill",
            startDate: calendar.date(byAdding: .day, value: -20, to: now) ?? now
        )
        habit4.status = .active
        habits.append(habit4)
        
        let habit5 = Habit(
            name: "Journal Writing",
            habitDescription: "Write in gratitude journal",
            category: .creativity,
            frequency: .daily,
            type: .boolean,
            targetValue: 1,
            unit: nil,
            colorHex: "#FF9500",
            icon: "pencil",
            startDate: calendar.date(byAdding: .day, value: -15, to: now) ?? now
        )
        habit5.status = .active
        habits.append(habit5)
        
        let habit6 = Habit(
            name: "Weekly Budget Review",
            habitDescription: "Review and plan finances",
            category: .finance,
            frequency: .weekly,
            type: .boolean,
            targetValue: 1,
            unit: nil,
            colorHex: "#32D74B",
            icon: "chart.line.uptrend.xyaxis",
            startDate: calendar.date(byAdding: .day, value: -90, to: now) ?? now
        )
        habit6.status = .active
        habits.append(habit6)
        
        let habit7 = Habit(
            name: "Healthy Breakfast",
            habitDescription: "Eat nutritious breakfast",
            category: .health,
            frequency: .daily,
            type: .boolean,
            targetValue: 1,
            unit: nil,
            colorHex: "#FF2D55",
            icon: "fork.knife",
            startDate: calendar.date(byAdding: .day, value: -25, to: now) ?? now
        )
        habit7.status = .active
        habits.append(habit7)
        
        let habit8 = Habit(
            name: "Code Practice",
            habitDescription: "Practice coding skills",
            category: .learning,
            frequency: .daily,
            type: .duration,
            targetValue: 60,
            unit: "minutes",
            colorHex: "#AF52DE",
            icon: "laptopcomputer",
            startDate: calendar.date(byAdding: .day, value: -40, to: now) ?? now
        )
        habit8.status = .active
        habits.append(habit8)
        
        return habits
    }
}

