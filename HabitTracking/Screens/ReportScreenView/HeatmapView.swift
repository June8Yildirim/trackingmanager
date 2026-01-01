//
//  SelectedTabView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI

struct HeatmapView: View {
    let selectedPeriod: TimePeriod
    let activeHabits: [Habit]
    let colorScheme: ColorScheme
    
    var body: some View {
        // Period-specific views
        switch selectedPeriod {
        case .week:
            WeekCalendarView(habits: activeHabits, colorScheme: colorScheme)
                .frame(maxWidth: .infinity)
                .onAppear {
                    #if DEBUG
                    print("📊 HeatmapView (Week): \(activeHabits.count) active habits")
                    print("   WeekCalendarView rendered")
                    #endif
                }
        case .month:
            // Repository-style habit cards for monthly view
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Habit Completions")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    Spacer()
                }
                .padding(.horizontal)
                
                if activeHabits.isEmpty {
                    // Empty state for month view
                    VStack(spacing: 12) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 48))
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                        Text("No active habits")
                            .font(.headline)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .padding(.horizontal)
                } else {
                    // Repository-style 2-column grid view
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        ForEach(activeHabits.sorted(by: { habit1, habit2 in
                            let stats1 = getCompletionStats(for: habit1, period: selectedPeriod)
                            let stats2 = getCompletionStats(for: habit2, period: selectedPeriod)
                            return stats1.completed > stats2.completed
                        })) { habit in
                            RepositoryHabitCard(
                                habit: habit,
                                period: .month,
                                colorScheme: colorScheme
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onAppear {
                #if DEBUG
                print("📊 HeatmapView (Month): \(activeHabits.count) active habits")
                print("   Month view rendered")
                #endif
            }
        case .year:
            MonthCalendarView(habits: activeHabits, colorScheme: colorScheme)
                .frame(maxWidth: .infinity)
                .onAppear {
                    #if DEBUG
                    print("📊 HeatmapView (Year): \(activeHabits.count) active habits")
                    print("   MonthCalendarView rendered")
                    #endif
                }
        }
    }
}
