//
//  StreakView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//


import SwiftUI
import SwiftData


struct StreakView: View {
    let count: Int
    let label: String

    var body: some View {
        VStack {
            Text("🔥 \(count)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.orange)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

