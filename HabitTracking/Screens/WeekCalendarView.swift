// //
// //  WeekCalendarView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct WeekCalendarView2: View {
//     let habits: [Habit]
//     let colorScheme: ColorScheme
    
//     @State private var selectedWeek: Date = Date()
//     private let calendar = Calendar.current
    
//     private var weekInterval: DateInterval {
//         calendar.dateInterval(of: .weekOfYear, for: selectedWeek) ?? DateInterval(start: selectedWeek, end: selectedWeek)
//     }
    
//     private var weekDays: [Date] {
//         guard let interval = calendar.dateInterval(of: .weekOfYear, for: selectedWeek) else { return [] }
//         var days: [Date] = []
//         var currentDate = interval.start
        
//         for _ in 0..<7 {
//             days.append(currentDate)
//             currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
//         }
        
//         return days
//     }
    
//     private var weekRangeText: String {
//         let formatter = DateFormatter()
//         formatter.dateFormat = "MMM d"
        
//         if let first = weekDays.first, let last = weekDays.last {
//             let yearFormatter = DateFormatter()
//             yearFormatter.dateFormat = "yyyy"
            
//             if yearFormatter.string(from: first) == yearFormatter.string(from: last) {
//                 return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
//             } else {
//                 return "\(formatter.string(from: first)) - \(formatter.string(from: last))"
//             }
//         }
//         return ""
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
    
//     private var weekNavigationHeader: some View {
//         HStack {
//             Button(action: {
//                 selectedWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: selectedWeek) ?? selectedWeek
//             }) {
//                 Image(systemName: "chevron.left")
//                     .font(.headline)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
//                     .padding(8)
//                     .background(Color.backgroundSecondary(for: colorScheme))
//                     .clipShape(Circle())
//             }
            
//             Spacer()
            
//             VStack(spacing: 4) {
//                 Text(weekRangeText)
//                     .font(.title3)
//                     .fontWeight(.bold)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
                
//                 Text("Week View")
//                     .font(.caption)
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//             }
            
//             Spacer()
            
//             Button(action: {
//                 selectedWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: selectedWeek) ?? selectedWeek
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
//             weekNavigationHeader
            
//             if habits.isEmpty {
//                 emptyStateView
//             } else {
//                 habitsListView
//             }
//         }
//     }
    
//     private var habitsListView: some View {
//         ScrollView {
//             VStack(spacing: 16) {
//                 ForEach(habits, id: \.id) { habit in
//                     WeekHabitRowView(
//                         habit: habit,
//                         weekDays: weekDays,
//                         colorScheme: colorScheme,
//                         isCompleted: isCompleted
//                     )
//                 }
//             }
//             .padding(.horizontal)
//         }
//     }
// }