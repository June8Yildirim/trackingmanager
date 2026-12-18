//
//  StatCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI

// MARK: - Repository Style Card Components

struct StatCard: View {
    let title: String
    let icon: String
    let iconColor: Color
    let value: String
    let subtitle: String
    let colorScheme: ColorScheme
    var emoji: String? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: 24, height: 24)
                    .background(iconColor.opacity(0.15), in: Circle())
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            Text(value)
                .font(.title.weight(.medium).monospacedDigit())
                .foregroundColor(Color.textPrimary(for: colorScheme))

            Text(subtitle)
                .font(.caption)
                .foregroundColor(Color.textTertiary(for: colorScheme))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .identityCard(tint: iconColor)
        .accessibilityElement(children: .combine)
    }
}
