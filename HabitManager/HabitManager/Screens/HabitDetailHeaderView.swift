//
//  HabitDetailHeaderView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation

// MARK: - Habit Detail Header

struct HabitDetailHeaderView: View {
    let habit: Habit
    
    var body: some View {
        VStack(spacing: 16) {
            // Icon and Basic Info
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(habit.swiftUIColor.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: habit.icon)
                        .foregroundColor(habit.swiftUIColor)
                        .font(.system(size: 28, weight: .medium))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if let description = habit.habitDescription {
                        Text(description)
                            .font(.body)
                            .foregroundColor(.secondary)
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
                    }
                }
                
                Spacer()
            }
            
            // Current Streak
            if habit.currentStreak > 0 {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(habit.currentStreak) day streak")
                        .font(.headline)
                        .fontWeight(.medium)
                    Spacer()
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                .cornerRadius(12)
            }
        }
    }
}

