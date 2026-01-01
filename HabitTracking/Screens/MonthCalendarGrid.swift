// //
// //  MonthCalendarGrid.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct MonthCalendarGrid2: View {
//     let habits: [Habit]
//     let year: Int
//     let month: Int
//     let colorScheme: ColorScheme
    
//     private let calendar = Calendar.current
    
//     private var monthDate: Date {
//         var components = DateComponents()
//         components.year = year
//         components.month = month
//         components.day = 1
//         return calendar.date(from: components) ?? Date()
//     }
    
//     private var monthInterval: DateInterval {
//         calendar.dateInterval(of: .month, for: monthDate) ?? DateInterval(start: monthDate, end: monthDate)
//     }
    
//     private var daysInMonth: [Date] {
//         guard let interval = calendar.dateInterval(of: .month, for: monthDate) else { return [] }
//         var days: [Date] = []
//         var currentDate = interval.start
        
//         while currentDate < interval.end {
//             days.append(currentDate)
//             currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
//         }
        
//         return days
//     }
    
//     private var monthName: String {
//         let formatter = DateFormatter()
//         formatter.dateFormat = "MMMM yyyy"
//         return formatter.string(from: monthDate)
//     }
    
//     private func isCompleted(habit: Habit, date: Date) -> Bool {
//         let dayStart = calendar.startOfDay(for: date)
//         let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
//         return habit.completions.contains { completion in
//             completion.status == .completed &&
//             completion.date >= dayStart &&
//             completion.date < dayEnd
//         }
//     }
    
//     private func getHabitAbbreviation(_ habit: Habit) -> String {
//         let words = habit.name.split(separator: " ")
//         if words.count >= 2 {
//             return String(words[0].prefix(1)) + String(words[1].prefix(1))
//         } else {
//             return String(habit.name.prefix(3)).capitalized
//         }
//     }
    
//     var body: some View {
//         VStack(spacing: 0) {
//             // Month header
//             HStack {
//                 Text(monthName)
//                     .font(.headline)
//                     .fontWeight(.bold)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
//                 Spacer()
//             }
//             .padding(.bottom, 12)
            
//             if habits.isEmpty {
//                 Text("No active habits")
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//                     .padding()
//             } else {
//                 ScrollView(.horizontal, showsIndicators: false) {
//                     HStack(spacing: 0) {
//                         // Day number column
//                         VStack(spacing: 2) {
//                             // Header
//                             Text("Day")
//                                 .font(.caption2)
//                                 .fontWeight(.medium)
//                                 .foregroundColor(Color.textSecondary(for: colorScheme))
//                                 .frame(width: 30, height: 24)
//                                 .padding(.bottom, 4)
                            
//                             // Day numbers
//                             ForEach(daysInMonth, id: \.self) { date in
//                                 let day = calendar.component(.day, from: date)
//                                 let isToday = calendar.isDate(date, inSameDayAs: Date())
                                
//                                 Text("\(day)")
//                                     .font(.caption2)
//                                     .fontWeight(isToday ? .bold : .regular)
//                                     .foregroundColor(isToday ? .blue : Color.textPrimary(for: colorScheme))
//                                     .frame(width: 30, height: 10)
//                             }
//                         }
//                         .padding(.trailing, 8)
                        
//                         // Habit columns
//                         ForEach(habits, id: \.id) { habit in
//                             YearHabitColumn(
//                                 habit: habit,
//                                 daysInMonth: daysInMonth,
//                                 colorScheme: colorScheme,
//                                 calendar: calendar,
//                                 isCompleted: { h, d in self.isCompleted(habit: h, date: d) },
//                                 abbreviation: getHabitAbbreviation(habit)
//                             )
//                         }
//                     }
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