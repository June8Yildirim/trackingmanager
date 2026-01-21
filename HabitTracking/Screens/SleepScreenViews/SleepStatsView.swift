//
//  SleepStatsView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct SleepStatsView: View {
    let records: [SleepRecord]
    @Environment(\.colorScheme) private var colorScheme
    
    private var averageSleep: Double {
        guard !records.isEmpty else { return 0 }
        let total = records.reduce(0.0) { $0 + $1.durationInHours }
        return total / Double(records.count)
    }
    
    private var averageSleepFormatted: String {
        let hours = Int(averageSleep)
        let minutes = Int((averageSleep - Double(hours)) * 60)
        return "\(hours)h \(minutes)m"
    }
    
    private var optimalDays: Int {
        records.filter { $0.isOptimalDuration }.count
    }
    
    private var optimalPercentage: Double {
        guard !records.isEmpty else { return 0 }
        return Double(optimalDays) / Double(records.count) * 100
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.headline)
                .padding(.horizontal)
            
            HStack(spacing: 12) {
                // Average Sleep
                SleepStatCard(
                    title: "Average Sleep",
                    value: averageSleepFormatted,
                    icon: "clock.fill",
                    color: Color.blue
                )
                
                // Optimal Days
                SleepStatCard(
                    title: "Optimal Days",
                    value: "\(optimalDays)",
                    subtitle: "\(Int(optimalPercentage))%",
                    icon: "checkmark.circle.fill",
                    color: Color.green
                )
            }
            .padding(.horizontal)
        }
    }
}

struct SleepStatCard: View {
    let title: String
    let value: String
    var subtitle: String? = nil
    let icon: String
    let color: Color
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.backgroundSecondaryColor(for: colorScheme))
        .cornerRadius(12)
    }
}
