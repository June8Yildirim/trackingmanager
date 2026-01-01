// //
// //  StatCard.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //
// import SwiftUI

 
// // MARK: - Repository Style Card Components

// struct StatCard2: View {
//     let title: String
//     let icon: String
//     let iconColor: Color
//     let value: String
//     let subtitle: String
//     let colorScheme: ColorScheme
//     var emoji: String? = nil
    
//     var body: some View {
//         VStack(alignment: .leading, spacing: 12) {
//             HStack {
//                 Image(systemName: icon)
//                     .foregroundColor(iconColor)
//                     .font(.title3)
//                 Spacer()
//                 if let emoji = emoji {
//                     Text(emoji)
//                         .font(.title2)
//                 }
//             }
            
//             VStack(alignment: .leading, spacing: 4) {
//                 Text(value)
//                     .font(.system(size: 32, weight: .bold))
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
                
//                 Text(title)
//                     .font(.subheadline)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//                     .fontWeight(.medium)
                
//                 Text(subtitle)
//                     .font(.caption)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//             }
//         }
//         .padding()
//         .frame(maxWidth: .infinity, alignment: .leading)
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(Color.backgroundSecondary(for: colorScheme))
//         )
//         .overlay(
//             RoundedRectangle(cornerRadius: 16)
//                 .stroke(Color.border(for: colorScheme), lineWidth: 1)
//         )
//         .shadow(color: Color.shadow(for: colorScheme), radius: 8, x: 0, y: 2)
//     }
// }
