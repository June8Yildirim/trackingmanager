//
//  TodaysProgressView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation


// MARK: - Today's Progress View

struct TodaysProgressView: View {
    let habits: [Habit]
    
    private var completedCount: Int {
        habits.filter { $0.isCompletedToday }.count
    }
    
    private var progressPercentage: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completedCount) / Double(habits.count)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Progress")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(completedCount)/\(habits.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: progressPercentage) {
                HStack {
                    Text("\(Int(progressPercentage * 100))% Complete")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if completedCount == habits.count && !habits.isEmpty {
                        Text("🎉 All done!")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            .progressViewStyle(LinearProgressViewStyle(tint: .green))
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

 
