//
//  SleepRecordRow.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct SleepRecordRow: View {
    let record: SleepRecord
    @Environment(\.colorScheme) private var colorScheme
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Quality indicator
            Circle()
                .fill(record.quality.color)
                .frame(width: 12, height: 12)
            
            // Date
            Text(dateFormatter.string(from: record.date))
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            // Duration
            Text(record.formattedDuration)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(record.isOptimalDuration ? .green : .orange)
            
            // Quality emoji
            Text(record.quality.emoji)
                .font(.title3)
        }
        .padding()
        .background(Color.backgroundSecondaryColor(for: colorScheme))
        .cornerRadius(8)
    }
}
