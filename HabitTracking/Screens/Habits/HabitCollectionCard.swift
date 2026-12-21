//
//  HabitCollectionCard.swift
//  HabitTracking
//
//  A habit's card in the Habits tab: who it is (icon, name, schedule) and how it's going
//  (streak, last 7 days, 30-day completion). No check-off button: that's Home's job.
//

import SwiftUI

struct HabitCollectionCard: View {
    let habit: Habit
    let snapshot: HabitSnapshot
    @Environment(\.colorScheme) private var colorScheme

    private var color: Color { habit.swiftUIColor }
    private var isInactive: Bool { !habit.isActiveStatus }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                HabitIconTile(icon: habit.icon, color: color, size: 46)
                    .saturation(isInactive ? 0.2 : 1)
                VStack(alignment: .leading, spacing: 3) {
                    Text(habit.name)
                        .font(.headline)
                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                        .lineLimit(2)
                    Text(habit.scheduleText)
                        .font(.subheadline)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                        .lineLimit(1)
                    if !habit.tagList.isEmpty {
                        Text(habit.tagList.map { "#" + $0 }.joined(separator: "  "))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(color)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 8)
                streakBadge
            }

            HStack(alignment: .center, spacing: 10) {
                HabitHeatmapView(habit: habit, cellSize: 13, spacing: 5)
                Spacer(minLength: 4)
                if habit.longestStreak > 0 {
                    Text("best \(habit.longestStreak)")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                }
                if let rate = snapshot.rate {
                    Text(rate, format: .percent.precision(.fractionLength(0)))
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(color.opacity(0.12), in: Capsule())
                }
            }
            if let label = statusLabel {
                Label(label.text, systemImage: label.icon)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
            }
        }
        .padding(14)
        .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(alignment: .leading) {
            // A thin stripe in the habit's color ties the card to it at a glance
            UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 18, style: .continuous)
                .fill(color.opacity(isInactive ? 0.3 : 0.9))
                .frame(width: 4)
        }
        .opacity(isInactive ? 0.85 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    private var streakBadge: some View {
        VStack(spacing: 0) {
            HStack(spacing: 3) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(habit.currentStreak > 0 ? Color.orange : Color.secondary.opacity(0.5))
                Text("\(habit.currentStreak)")
                    .font(.title3.weight(.bold).monospacedDigit())
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                    .contentTransition(.numericText())
            }
            Text(habit.currentStreak == 1 ? "day" : "days")
                .font(.caption2)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
        }
    }

    private var statusLabel: (text: String, icon: String)? {
        switch habit.status {
        case .paused: ("Paused", "pause.circle")
        case .archived, .completed: ("Archived", "archivebox")
        default: nil
        }
    }

    private var accessibilityText: String {
        var parts = [habit.name, habit.scheduleText,
                     "\(habit.currentStreak) day streak", "best \(habit.longestStreak)"]
        if let rate = snapshot.rate { parts.append("\(Int((rate * 100).rounded())) percent in the last 30 days") }
        if let statusLabel { parts.append(statusLabel.text) }
        return parts.joined(separator: ", ")
    }
}

/// The habit's symbol on a rounded tile in its color.
struct HabitIconTile: View {
    let icon: String
    let color: Color
    var size: CGFloat = 46

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color.gradient, in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// One figure in the summary strip or the detail screen's stats grid.
struct HabitStatTile: View {
    let value: String
    let label: String
    var icon: String? = nil
    var tint: Color = .accent
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon).foregroundStyle(tint)
                }
                Text(value)
                    .font(.title3.weight(.bold).monospacedDigit())
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
