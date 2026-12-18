//
//  DayMoodCell.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftData
import SwiftUI

struct DayMoodCell: View {
    @Environment(\.colorScheme) private var colorScheme
    let dailyMood: DailyMoodCalendar
    @Binding var selectedDate: Date
    @State private var popTrigger = 0

    private var isSelected: Bool { Calendar.current.isDate(selectedDate, inSameDayAs: dailyMood.date) }

    /// Selected day: primary ink. Today: the accent. Otherwise no border.
    private var cellBorder: Color {
        if isSelected { return Color.textPrimary(for: colorScheme).opacity(0.7) }
        if dailyMood.isToday { return Color.accent }
        return .clear
    }

    var body: some View {
        VStack(spacing: 2) {
            Text(dailyMood.dayOfMonth)
                .font(.caption)
                .foregroundColor(
                    dailyMood.isToday
                        ? Color.textPrimary(for: colorScheme)
                        : Color.textSecondary(for: colorScheme)
                )

            if let emoji = dailyMood.emoji, let color = dailyMood.color {
                Text(emoji)
                    .font(.system(size: 16))
                    .moodPop(trigger: popTrigger, color: color, ringSize: 28)
            } else {
                // No mood yet: a small faint dot
                Circle()
                    .fill(Color.textTertiary(for: colorScheme).opacity(0.35))
                    .frame(width: 6, height: 6)
                    .frame(width: 16, height: 16)
            }
        }
        .frame(width: 40, height: 40)
        // Each day is filled with its mood's color, so a month reads as a map of colored days
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(dailyMood.color.map { $0.opacity(colorScheme == .dark ? 0.32 : 0.26) }
                      ?? Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(cellBorder, lineWidth: isSelected ? 2 : 1.5)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            selectedDate = dailyMood.date
        }
        // A mood was just logged or changed for this day: pop once the entry sheet has closed
        .onChange(of: dailyMood.emoji) { _, newMood in
            guard newMood != nil else { return }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(350))
                popTrigger += 1
            }
        }

    }
}
