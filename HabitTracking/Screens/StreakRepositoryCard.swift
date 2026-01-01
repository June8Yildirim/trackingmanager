// //
// //  StreakRepositoryCard.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //

// import SwiftUI

// struct StreakRepositoryCard2: View {
//     let habit: Habit
//     let rank: Int
//     let colorScheme: ColorScheme
    
//     var body: some View {
//         HStack(spacing: 16) {
//             // Rank badge
//             ZStack {
//                 Circle()
//                     .fill(habit.swiftUIColor.opacity(0.2))
//                     .frame(width: 40, height: 40)
                
//                 Text("\(rank)")
//                     .font(.headline)
//                     .fontWeight(.bold)
//                     .foregroundColor(habit.swiftUIColor)
//             }
            
//             // Habit icon
//             ZStack {
//                 Circle()
//                     .fill(habit.swiftUIColor.opacity(0.15))
//                     .frame(width: 50, height: 50)
                
//                 Image(systemName: habit.icon)
//                     .foregroundColor(habit.swiftUIColor)
//                     .font(.title3)
//             }
            
//             // Habit info
//             VStack(alignment: .leading, spacing: 4) {
//                 Text(habit.name)
//                     .font(.headline)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
                
//                 Text(habit.category.displayName)
//                     .font(.caption)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))

//             }
            
//             Spacer()
            
//             // Streak info
//             VStack(alignment: .trailing, spacing: 4) {
//                 HStack(spacing: 4) {
//                     Image(systemName: "flame.fill")
//                         .foregroundColor(.orange)
//                         .font(.caption)
//                     Text("\(habit.currentStreak)")
//                         .font(.headline)
//                         .fontWeight(.bold)
//                 }
                
//                 Text("days")
//                     .font(.caption2)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//             }
//         }
//         .padding()
//         .background(
//             RoundedRectangle(cornerRadius: 12)
//                 .fill(Color.backgroundPrimary(for: colorScheme))
//         )
//         .overlay(
//             RoundedRectangle(cornerRadius: 12)
//                 .stroke(Color.backgroundTertiaryColor(for: colorScheme).opacity(0.1), lineWidth: 1)
//         )
//         .shadow(color: Color.shadow(for: colorScheme), radius: 5, x: 0, y: 2)
//     }
// }
