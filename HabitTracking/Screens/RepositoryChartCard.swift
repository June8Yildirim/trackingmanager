// //
// //  RepositoryChartCard.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct RepositoryChartCard2<Content: View>: View {
//     let title: String
//     let icon: String
//     let colorScheme: ColorScheme
//     @ViewBuilder let content: Content
    
//     var body: some View {
//         VStack(alignment: .leading, spacing: 16) {
//             HStack {
//                 Image(systemName: icon)
//                     .foregroundColor(Color.blue)
//                     .font(.title3)
//                 Text(title)
//                     .font(.headline)
//                     .fontWeight(.semibold)
//                 Spacer()
//             }
            
//             content
//         }
//         .padding()
//         .background(
//             RoundedRectangle(cornerRadius: 16)
//                 .fill(Color.backgroundPrimary(for: colorScheme))
//         )
//         .overlay(
//             RoundedRectangle(cornerRadius: 16)
//                 .stroke(Color.backgroundTertiaryColor(for: colorScheme), lineWidth: 1)
//         )
//         .shadow(color: Color.shadow(for: colorScheme), radius: 8, x: 0, y: 2)
//     }
// }