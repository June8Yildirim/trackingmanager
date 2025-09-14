//
//  HabitRowView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import Foundation
import SwiftData
import SwiftUI

// MARK: - Habit Row View

struct HabitRowView: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @Environment(TimerViewModel.self) private var timer
    @State private var showingDetail = false

    var body: some View {
        HStack(spacing: 12) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.system(size: 20, weight: .medium))
            }

            // Habit Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Spacer()
                    if timer.isRunning(for: habit.id) {
                        Text("\(timer.getFormattedTime(for: habit.id)) sn")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(habit.swiftUIColor.opacity(0.2))
                        .foregroundColor(habit.swiftUIColor)
                        .cornerRadius(4)
                                        }
                    if habit.currentStreak > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                                .font(.caption)
                            Text("\(habit.currentStreak)")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.orange)
                        }
                    }
                }

                HStack {
                    Text(habit.category.displayName)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(habit.swiftUIColor.opacity(0.2))
                        .foregroundColor(habit.swiftUIColor)
                        .cornerRadius(4)

                    Text(habit.frequency.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()
                    if habit.status == .disactive {
                        ActivationStatusView(habit: habit)
                    } else {
                        // Completion Status
                        CompletionStatusView(habit: habit)
                    }
                }
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 5)
        .overlay {

            RoundedRectangle(cornerRadius: 12)
                .stroke(habit.swiftUIColor, lineWidth: 2)

        }
        .contentShape(Rectangle())
        .onTapGesture {
            showingDetail = true
        }
        .sheet(isPresented: $showingDetail) {
            HabitDetailView(habit: habit)
        }
    }
 

}
// MARK: - Preview Support
#Preview("Habit List") {
    let container = ModelContainer.habitTrackerContainer
    let timerManager = TimerViewModel()
    
  return    HabitListView()
        .modelContainer(container)
        .environment(timerManager)
}
