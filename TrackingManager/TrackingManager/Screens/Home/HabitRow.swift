import SwiftData
//
//  HabitRow.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-29.
//
import SwiftUI

// Simple Goal Row View
struct HabitRow: View {
    let habit: Habit

    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        PrimaryCardStyle {
            HStack {
                Image(systemName: habit.icon)
                    .foregroundColor(
                       
                             Color.textTertiary(for: colorScheme)
                            
                    )
                    .frame(width: 40)

                VStack(alignment: .leading) {
                    Text(habit.title)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    Text(
                        "\(habit.getNextScheduledDate()?.formattedDate ?? "0") Next Occurrence"
                    )
                    .font(.caption)
                    .foregroundColor(Color.textSecondary(for: colorScheme))

                }

                Spacer()
                
//                Text("\(habit.getCompletionRate(for:)")
//                        .font(.caption)
//                        .foregroundColor(isOverDue ? Color.textQuaternary(for: colorScheme) : Color.textPrimary(for: colorScheme))
//               

            }
        }
    }
}
