//
//  MoodStatCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData

struct MoodStatCard: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    let period: DateInterval
    let colorScheme: ColorScheme
    
    private var averageMood: Double? {
        let relevantMoods = moods.filter { period.contains($0.moodDate) }
        guard !relevantMoods.isEmpty else { return nil }
        
        let moodValues = relevantMoods.map { mood -> Int in
            switch mood.moodType.category {
            case .positive:
                switch mood.moodType {
                case .ecstatic, .excited: return 5
                case .happy, .loved, .proud, .grateful: return 4
                default: return 4
                }
            case .neutral:
                return 3
            case .negative:
                return 2
            }
        }
        return Double(moodValues.reduce(0, +)) / Double(moodValues.count)
    }
    
    private var moodDescription: String? {
        guard let avgMood = averageMood else { return nil }
        switch avgMood {
        case 4.5...5.0: return "Very Happy"
        case 3.5..<4.5: return "Happy"
        case 2.5..<3.5: return "Neutral"
        case 1.5..<2.5: return "Sad"
        default: return "Very Sad"
        }
    }
    
    private var moodEmoji: String? {
        guard let avgMood = averageMood else { return nil }
        switch avgMood {
        case 4.5...5.0: return "😄"
        case 3.5..<4.5: return "😊"
        case 2.5..<3.5: return "😐"
        case 1.5..<2.5: return "😔"
        default: return "😢"
        }
    }
    
    var body: some View {
        if let avgMood = averageMood, let description = moodDescription, let emoji = moodEmoji {
            StatCard(
                title: "Mood",
                icon: "heart.fill",
                iconColor: .pink,
                value: String(format: "%.1f", avgMood),
                subtitle: description,
                colorScheme: colorScheme,
                emoji: emoji
            )
        }
    }
}


