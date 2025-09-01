//
//  HabitRecentActivityView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation
// MARK: - Recent Activity View

struct HabitRecentActivityView: View {
    let habit: Habit
    
    private var recentCompletions: [HabitCompletion] {
        habit.completions
            .sorted { $0.date > $1.date }
            .prefix(10)
            .map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if recentCompletions.isEmpty {
                Text("No activity yet")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                ForEach(recentCompletions) { completion in
                    HStack {
                        Circle()
                            .fill(completion.status.color)
                            .frame(width: 8, height: 8)
                        
                        Text(completion.date, style: .date)
                            .font(.body)
                        
                        Spacer()
                        
                        Text(completion.displayValue)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(completion.status.color)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}
