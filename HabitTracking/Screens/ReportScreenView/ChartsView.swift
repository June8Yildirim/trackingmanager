//
//  ChartsView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI

struct ChartsView: View {
    let activeHabits: [Habit]
    let moods: [Mood]
    let selectedPeriod: TimePeriod
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        // Charts Section - Repository Style
        VStack(spacing: 16) {
            // Habit Completion Chart Card
            if !activeHabits.isEmpty {
                RepositoryChartCard(
                    title: "Completion Trends",
                    icon: "chart.line.uptrend.xyaxis",
                    colorScheme: colorScheme
                ) {
                    HabitCompletionChart(habits: activeHabits, period: selectedPeriod)
                        .frame(height: 200)
                }
            }
            
            // Mood Trend Chart Card
            if !moods.isEmpty {
                RepositoryChartCard(
                    title: "Mood Trends",
                    icon: "heart.circle.fill",
                    colorScheme: colorScheme
                ) {
                    MoodTrendChart(moods: moods, period: selectedPeriod)
                        .frame(height: 200)
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom)
    }
}
