// //
// //  WeekHabitRowView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct WeekHabitRowView2: View {
//     let habit: Habit
//     let weekDays: [Date]
//     let colorScheme: ColorScheme
//     let isCompleted: (Habit, Date) -> Bool
    
//     private let calendar = Calendar.current
    
//     private var completedCount: Int {
//         weekDays.filter { isCompleted(habit, $0) }.count
//     }
    
//     var body: some View {
//         VStack(alignment: .leading, spacing: 12) {
//             // Habit header
//             HStack(spacing: 12) {
//                 Image(systemName: habit.icon)
//                     .foregroundColor(habit.swiftUIColor)
//                     .font(.title3)
//                     .frame(width: 32, height: 32)
                
//                 Text(habit.name)
//                     .font(.headline)
//                     .fontWeight(.semibold)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
                
//                 Spacer()
                
//                 Text("\(completedCount)/7")
//                     .font(.subheadline)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//             }
            
//             // Week days grid
//             HStack(spacing: 8) {
//                 ForEach(weekDays, id: \.self) { date in
//                     WeekDayView(
//                         habit: habit,
//                         date: date,
//                         colorScheme: colorScheme,
//                         isCompleted: isCompleted(habit, date)
//                     )
//                 }
//             }
//         }
//         .padding()
//         .background(
//             RoundedRectangle(cornerRadius: 12)
//                 .fill(Color.backgroundPrimary(for: colorScheme))
//         )
//         .overlay(
//             RoundedRectangle(cornerRadius: 12)
//                 .stroke(Color.primaryBorderLight.opacity(0.2), lineWidth: 1)
//         )
//     }
// }