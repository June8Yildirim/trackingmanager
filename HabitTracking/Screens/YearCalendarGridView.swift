// //
// //  YearCalendarGridView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct YearCalendarGridView2: View {
//     let habits: [Habit]
//     let colorScheme: ColorScheme
    
//     @State private var selectedYear: Int
//     @State private var selectedMonth: Int = 1
    
//     private let calendar = Calendar.current
//     private let monthFormatter: DateFormatter = {
//         let formatter = DateFormatter()
//         formatter.dateFormat = "MMMM yyyy"
//         return formatter
//     }()
    
//     private let dayFormatter: DateFormatter = {
//         let formatter = DateFormatter()
//         formatter.dateFormat = "EEE"
//         return formatter
//     }()
    
//     init(habits: [Habit], colorScheme: ColorScheme) {
//         self.habits = habits
//         self.colorScheme = colorScheme
//         let now = Date()
//         let components = Calendar.current.dateComponents([.year], from: now)
//         _selectedYear = State(initialValue: components.year ?? Calendar.current.component(.year, from: now))
//     }
    
//     private var yearStart: Date {
//         var components = DateComponents()
//         components.year = selectedYear
//         components.month = 1
//         components.day = 1
//         return calendar.date(from: components) ?? Date()
//     }
    
//     var body: some View {
//         VStack(spacing: 0) {
//             // Year navigation header
//             HStack {
//                 Button(action: { selectedYear -= 1 }) {
//                     Image(systemName: "chevron.left")
//                         .font(.headline)
//                         .foregroundColor(Color.textPrimary(for: colorScheme))
//                         .padding(8)
//                         .background(Color.backgroundSecondary(for: colorScheme))
//                         .clipShape(Circle())
//                 }
                
//                 Spacer()
                
//                 Text("\(selectedYear)")
//                     .font(.title2)
//                     .fontWeight(.bold)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
                
//                 Spacer()
                
//                 Button(action: { selectedYear += 1 }) {
//                     Image(systemName: "chevron.right")
//                         .font(.headline)
//                         .foregroundColor(Color.textPrimary(for: colorScheme))
//                         .padding(8)
//                         .background(Color.backgroundSecondary(for: colorScheme))
//                         .clipShape(Circle())
//                 }
//             }
//             .padding(.horizontal)
//             .padding(.vertical, 12)
            
//             // Months grid
//             ScrollView {
//                 LazyVStack(spacing: 20) {
//                     ForEach(1...12, id: \.self) { month in
//                         MonthCalendarGrid(
//                             habits: habits,
//                             year: selectedYear,
//                             month: month,
//                             colorScheme: colorScheme
//                         )
//                     }
//                 }
//                 .padding(.horizontal)
//                 .padding(.bottom)
//             }
//         }
//     }
// }