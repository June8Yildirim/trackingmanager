//
//  DayMoodCell.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftData
import SwiftUI

struct DayMoodCell: View {
    @Environment(\.colorScheme) private var colorScheme
    let dailyMood: DailyMoodCalendar
    @Binding var selectedDate: Date
    var body: some View {
        VStack(spacing: 2) {
            Text(dailyMood.dayOfMonth)
                .font(.caption)
                .foregroundColor(
                    dailyMood.isToday
                        ? Color.textPrimary(for: colorScheme)
                        : Color.textSecondary(for: colorScheme)
                )

            if let mood = dailyMood.moodType {
                Text(mood.emoji)
                    .font(.system(size: 16))
            } else {
                Circle()
                    .fill(Color.backgroundTertiary(for: colorScheme))
                    .frame(width: 16, height: 16)
            }
        }
        .frame(width: 40, height: 40)
        .background(
            selectedDate == dailyMood.date
                ? Color.backgroundTertiary(for: colorScheme)
                : dailyMood.isToday
                    ? Color.backgroundSecondary(for: colorScheme)
                    : Color.backgroundTransparent(for: colorScheme)
        )
        .shadow(
            color: dailyMood.isToday ? Color.green : Color.clear,
            radius: 2,
            x: 3,
            y: 5
        )
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(
                    dailyMood.moodType?.color ?? .clear,
                    lineWidth: dailyMood.hasMood ? 2 : 0
                )
        )
        .onTapGesture {
            selectedDate = dailyMood.date
        }

    }
}
