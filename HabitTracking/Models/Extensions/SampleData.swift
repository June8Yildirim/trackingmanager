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
            
            // Add sample data directly using SwiftData
            let context = container.mainContext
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
            
            // Save all changes
            try context.save()
            
            return container
        } catch {
            fatalError("Failed to create preview container: \(error)")
        }
    }
}
 