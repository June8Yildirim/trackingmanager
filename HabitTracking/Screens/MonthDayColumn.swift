// //
// //  MonthDayColumn.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct MonthDayColumn2: View {
//     let daysInMonth: [Date]
//     let colorScheme: ColorScheme
//     let calendar: Calendar
    
//     var body: some View {
//         VStack(spacing: 2) {
//             Text("Day")
//                 .font(.caption2)
//                 .fontWeight(.medium)
//                 .foregroundColor(Color.textSecondary(for: colorScheme))
//                 .frame(width: 30, height: 24)
//                 .padding(.bottom, 4)
            
//             ForEach(daysInMonth, id: \.self) { date in
//                 let day = calendar.component(.day, from: date)
//                 let isToday = calendar.isDate(date, inSameDayAs: Date())
                
//                 Text("\(day)")
//                     .font(.caption2)
//                     .fontWeight(isToday ? .bold : .regular)
//                     .foregroundColor(isToday ? .blue : Color.textPrimary(for: colorScheme))
//                     .frame(width: 30, height: 10)
//             }
//         }
//         .padding(.trailing, 8)
//     }
// }