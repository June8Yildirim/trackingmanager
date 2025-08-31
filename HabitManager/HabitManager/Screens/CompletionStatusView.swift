//
//  CompletionStatusView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Completion Status View

struct CompletionStatusView: View {
    let habit: Habit
    
    private var todaysCompletion: HabitCompletion? {
        habit.todaysCompletion
    }
    
    var body: some View {
        Group {
            if let completion = todaysCompletion {
                HStack(spacing: 4) {
                    Circle()
                        .fill(completion.status.color)
                        .frame(width: 8, height: 8)
                    
                    Text(completion.displayValue)
                        .font(.caption2)
                        .foregroundColor(completion.status.color)
                }
            } else {
                HStack(spacing: 4) {
                    Circle()
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        .frame(width: 8, height: 8)
                    
                    Text("Pending")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct ActivationStatusView: View {
    let habit: Habit
    
    private var todayActivation: HabitActivation? {
        habit.todaysActivation
    }
    
    var body: some View {
        Group {
            if let activation = todayActivation {
                HStack(spacing: 4) {
                    Circle()
                        .fill(activation.status.color)
                        .frame(width: 8, height: 8)
                    
                    Text(activation.displayValue)
                        .font(.caption2)
                        .foregroundColor(activation.status.color)
                }
            } else {
                HStack(spacing: 4) {
                    Circle()
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        .frame(width: 8, height: 8)
                    
                    Text("Pending")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

