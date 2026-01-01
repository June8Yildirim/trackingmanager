// //
// //  MonthCalendarView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct MonthCalendarView2: View {
//     let habits: [Habit]
//     let colorScheme: ColorScheme
    
//     @State private var selectedMonth: Date = Date()
//     private let calendar = Calendar.current
    
//     private var monthInterval: DateInterval {
//         calendar.dateInterval(of: .month, for: selectedMonth) ?? DateInterval(start: selectedMonth, end: selectedMonth)
//     }
    
//     private var daysInMonth: [Date] {
//         guard let interval = calendar.dateInterval(of: .month, for: selectedMonth) else { return [] }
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
//         return formatter.string(from: selectedMonth)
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
    
//     private var monthNavigationHeader: some View {
//         HStack {
//             Button(action: {
//                 selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
//             }) {
//                 Image(systemName: "chevron.left")
//                     .font(.headline)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
//                     .padding(8)
//                     .background(Color.backgroundSecondary(for: colorScheme))
//                     .clipShape(Circle())
//             }
            
//             Spacer()
            
//             Text(monthName)
//                 .font(.title2)
//                 .fontWeight(.bold)
//                 .foregroundColor(Color.textPrimary(for: colorScheme))
            
//             Spacer()
            
//             Button(action: {
//                 selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
//             }) {
//                 Image(systemName: "chevron.right")
//                     .font(.headline)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
//                     .padding(8)
//                     .background(Color.backgroundSecondary(for: colorScheme))
//                     .clipShape(Circle())
//             }
//         }
//         .padding(.horizontal)
//     }
    
//     private var emptyStateView: some View {
//         VStack(spacing: 12) {
//             Image(systemName: "calendar.badge.exclamationmark")
//                 .font(.system(size: 48))
//                 .foregroundColor(Color.textSecondary(for: colorScheme))
//             Text("No active habits")
//                 .font(.headline)
//                 .foregroundColor(Color.textSecondary(for: colorScheme))
//         }
//         .frame(maxWidth: .infinity)
//         .padding(.vertical, 40)
//     }
    
//     var body: some View {
//         VStack(spacing: 16) {
//             monthNavigationHeader
            
//             if habits.isEmpty {
//                 emptyStateView
//             } else {
//                 monthCalendarGrid
//             }
//         }
//     }
    
//     private var monthCalendarGrid: some View {
//         ScrollView(.horizontal, showsIndicators: false) {
//             monthCalendarContent
//         }
//         .background(
//             RoundedRectangle(cornerRadius: 12)
//                 .fill(Color.backgroundPrimary(for: colorScheme))
//         )
//         .overlay(
//             RoundedRectangle(cornerRadius: 12)
//                 .stroke(Color.primaryBorderLight.opacity(0.2), lineWidth: 1)
//         )
//         .padding(.horizontal)
//     }
    
//     private var monthCalendarContent: some View {
//         HStack(spacing: 0) {
//             MonthDayColumn(daysInMonth: daysInMonth, colorScheme: colorScheme, calendar: calendar)
            
//             ForEach(habits, id: \.id) { habit in
//                 MonthHabitColumn(
//                     habit: habit,
//                     daysInMonth: daysInMonth,
//                     colorScheme: colorScheme,
//                     calendar: calendar,
//                     isCompleted: { h, d in self.isCompleted(habit: h, date: d) },
//                     abbreviation: getHabitAbbreviation(habit)
//                 )
//             }
//         }
//         .padding()
//     }
// }