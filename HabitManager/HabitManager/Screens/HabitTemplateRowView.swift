//
//  HabitTemplateRowView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation


struct HabitTemplateRowView: View {
    let template: HabitTemplate
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(hex: template.colorHex).opacity(0.2))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: template.icon)
                        .foregroundColor(Color(hex: template.colorHex))
                        .font(.system(size: 18, weight: .medium))
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(template.name)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    if let description = template.habitDescription {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    
                    HStack {
                        Text(template.category.displayName)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .cornerRadius(4)
                        
                        Text(template.frequency.displayName)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}
