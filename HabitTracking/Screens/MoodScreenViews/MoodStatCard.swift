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
    
    private var insights: MoodInsights {
        MoodInsights(moods: moods, habits: [], period: period)
    }

    var body: some View {
        let insights = insights
        if let top = insights.moodCounts.first {
            let logged = insights.entries.count
            StatCard(
                title: "Mostly \(top.mood.name)",
                icon: "heart.fill",
                iconColor: top.mood.color,
                value: top.mood.emoji,
                subtitle: "\(insights.goodDays) of \(logged) days felt good",
                colorScheme: colorScheme
            )
        }
    }
}
