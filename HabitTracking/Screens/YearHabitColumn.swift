// //
// //  YearHabitColumn.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct YearHabitColumn2: View {
//     let habit: Habit
//     let daysInMonth: [Date]
//     let colorScheme: ColorScheme
//     let calendar: Calendar
//     let isCompleted: (Habit, Date) -> Bool
//     let abbreviation: String
    
//     var body: some View {
//         VStack(spacing: 2) {
//             // Habit header
//             VStack(spacing: 2) {
//                 Image(systemName: habit.icon)
//                     .font(.caption)
//                     .foregroundColor(habit.swiftUIColor)
//                     .frame(height: 12)
                
//                 Text(abbreviation)
//                     .font(.caption2)
//                     .fontWeight(.medium)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//                     .lineLimit(1)
//                     .minimumScaleFactor(0.8)
//             }
//             .frame(width: 30, height: 24)
//             .padding(.bottom, 4)
            
//             // Completion squares
//             ForEach(daysInMonth, id: \.self) { date in
//                 let completed = isCompleted(habit, date)
//                 let isToday = calendar.isDate(date, inSameDayAs: Date())
                
//                 RoundedRectangle(cornerRadius: 2)
//                     .fill(completed ? habit.swiftUIColor : Color.gray.opacity(colorScheme == .dark ? 0.2 : 0.15))
//                     .frame(width: 10, height: 10)
//                     .overlay(
//                         Group {
//                             if isToday && !completed {
//                                 RoundedRectangle(cornerRadius: 2)
//                                     .stroke(habit.swiftUIColor.opacity(0.5), lineWidth: 1)
//                             }
//                         }
//                     )
//             }
//         }
//         .padding(.trailing, 4)
//     }
// }