//
//  EmptyStateView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation
// MARK: - Empty State View

struct EmptyStateView: View {
    let hasHabits: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: hasHabits ? "magnifyingglass" : "plus.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text(hasHabits ? "No habits found" : "No habits yet")
                    .font(.title2)
                    .fontWeight(.medium)
                
                Text(hasHabits ? "Try adjusting your search or filters" : "Create your first habit to get started")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity)
    }
}

#Preview("Empty State") {
    VStack {
        EmptyStateView(hasHabits: false)
        Divider()
        EmptyStateView(hasHabits: true)
    }
}
 
