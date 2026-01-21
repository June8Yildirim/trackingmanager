//
//  SleepSummaryCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct SleepSummaryCard: View {
    let record: SleepRecord
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "moon.zzz.fill")
                    .font(.title)
                    .foregroundColor(record.quality.color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Last Night's Sleep")
                        .font(.headline)
                    Text(record.formattedDuration)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(record.isOptimalDuration ? .green : .orange)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(record.quality.emoji)
                        .font(.title)
                    Text(record.quality.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Bedtime")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(record.formattedBedtime)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Wake Time")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(record.formattedWakeTime)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
            
            if record.timesAwakened > 0 {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("Awakened \(record.timesAwakened) time\(record.timesAwakened == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.backgroundSecondaryColor(for: colorScheme))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

struct EmptySleepCard: View {
    let selectedDate: Date
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "moon.zzz")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            
            Text("No sleep data for this date")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Tap the + button to log your sleep")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.backgroundSecondaryColor(for: colorScheme))
        .cornerRadius(12)
    }
}
