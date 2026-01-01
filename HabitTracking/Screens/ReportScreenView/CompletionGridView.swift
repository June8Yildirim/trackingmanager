//
//  CompletionGridView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI

struct CompletionGridView: View {
    let completionStats: (completed: Int, total: Int)
    let averageMood: Double?
    let activeHabits: [Habit]
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        // Repository-style grid layout
        LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ], spacing: 16) {
            // Completion Rate Card
            StatCard(
                title: "Completion",
                icon: "checkmark.circle.fill",
                iconColor: .green,
                value: {
                    let stats = completionStats
                    let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
                    return "\(Int(rate * 100))%"
                }(),
                subtitle: {
                    let stats = completionStats
                    return "\(stats.completed)/\(stats.total)"
                }(),
                colorScheme: colorScheme
            )
            
            // Average Mood Card
            if let avgMood = averageMood {
                StatCard(
                    title: "Mood",
                    icon: "heart.fill",
                    iconColor: .pink,
                    value: String(format: "%.1f", avgMood),
                    subtitle: getMoodDescription(for: avgMood),
                    colorScheme: colorScheme,
                    emoji: getMoodEmoji(for: avgMood)
                )
            }
            
            // Total Habits Card
            StatCard(
                title: "Active Habits",
                icon: "list.bullet",
                iconColor: .blue,
                value: "\(activeHabits.count)",
                subtitle: "Currently tracking",
                colorScheme: colorScheme
            )
            
            // Total Streaks Card
            let totalStreaks = activeHabits.reduce(0) { $0 + $1.currentStreak }
            StatCard(
                title: "Total Streaks",
                icon: "flame.fill",
                iconColor: .orange,
                value: "\(totalStreaks)",
                subtitle: "Combined days",
                colorScheme: colorScheme
            )
            
            // Longest Streak Card
            if let longestStreak = activeHabits.map({ $0.longestStreak }).max(), longestStreak > 0 {
                StatCard(
                    title: "Best Streak",
                    icon: "star.fill",
                    iconColor: .yellow,
                    value: "\(longestStreak)",
                    subtitle: "Days in a row",
                    colorScheme: colorScheme
                )
            }
            
            // Completion Rate Card
            let stats = completionStats
            let rate = stats.total > 0 ? Double(stats.completed) / Double(stats.total) : 0.0
            StatCard(
                title: "Success Rate",
                icon: "chart.bar.fill",
                iconColor: rate >= 0.8 ? .green : rate >= 0.5 ? .orange : .red,
                value: "\(Int(rate * 100))%",
                subtitle: "This period",
                colorScheme: colorScheme
            )
        }
        .padding(.horizontal)
    }
    
    private func getMoodDescription(for value: Double) -> String {
        if value >= 4.5 { return "Very Happy" }
        else if value >= 3.5 { return "Happy" }
        else if value >= 2.5 { return "Neutral" }
        else if value >= 1.5 { return "Sad" }
        else { return "Very Sad" }
    }
    
    private func getMoodEmoji(for value: Double) -> String {
        if value >= 4.5 { return "😄" }
        else if value >= 3.5 { return "😊" }
        else if value >= 2.5 { return "😐" }
        else if value >= 1.5 { return "😔" }
        else { return "😢" }
    }
}
