//
//  WeeklyGoalsView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-26.
//

import SwiftUI

struct WeeklyGoalsView: View {
    let weeklyData = sampleGoals.getWeeklyData()
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color.backgroundPrimary(for: colorScheme)

            List {
                ForEach(weeklyData) { goal in

                    Section {
                        PrimaryCardStyle{
                            VStack(alignment: .leading) {
                                
                                HStack {
                                    ForEach(goal.weekdays) { day in
                                        VStack {
                                            Text(day.dayName.prefix(1))  // Shows first letter of day (M, T, W, etc.)
                                                .font(.caption)
                                            
                                            // Status indicator with appropriate emoji
                                            Text(getStatusEmoji(day.status))
                                                .font(.title3)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.31))
                            .cornerRadius(8)
                        }
                    } header: {
                        Text(goal.title)
                            .font(.headline)
                            .padding(.bottom, 4)
                    }
                }
                .listRowBackground(Color.clear)
            }
          

            .listStyle(.plain)
        }
    }
    private func getStatusEmoji(_ status: Int) -> String {
        switch status {
        case 1: return "✅"  // Completed
        case 2: return "🟡"  // Active
        case 3: return "⏭️"  // Skipped
        default: return "⭕️"// "⚪️"  // Not Started
        }
    }
}

#Preview {
    WeeklyGoalsView()
}
