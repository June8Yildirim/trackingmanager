// //
// //  SelectedTabView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //

// import SwiftUI

// struct HeatmapView: View {
//     let selectedPeriod: ReportView.TimePeriod
//     let activeHabits: [Habit]
//     let colorScheme: ColorScheme
    
//     private func getPeriodDates(for period: ReportView.TimePeriod) -> DateInterval {
//         let calendar = Calendar.current
//         let now = Date()
        
//         switch period {
//         case .week:
//             return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
//         case .month:
//             return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//         case .year:
//             return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
//         }
//     }
    
//     private func getCompletionStats(for habit: Habit, period: ReportView.TimePeriod) -> (completed: Int, expected: Int, rate: Double) {
//         let periodInterval = getPeriodDates(for: period)
//         let expected = habit.getExpectedCompletions(for: periodInterval)
//         let completed = habit.completions.filter { completion in
//             periodInterval.contains(completion.date) && completion.status == .completed
//         }.count
        
//         let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        
//         return (completed, expected, rate)
//     }
    
//     var body: some View {
        
//         // Period-specific views
//         Group {
//             switch selectedPeriod {
//             case .week:
//                 WeekCalendarView(habits: activeHabits, colorScheme: colorScheme)
//             case .year:
//                 // Repository-style habit cards for monthly view
//                 VStack(alignment: .leading, spacing: 16) {
//                     HStack {
//                         Text("Habit Completions")
//                             .font(.title2)
//                             .fontWeight(.bold)
//                         Spacer()
//                     }
//                     .padding(.horizontal)
                    
//                     // Repository-style 2-column grid view
//                     LazyVGrid(columns: [
//                         GridItem(.flexible(), spacing: 12),
//                         GridItem(.flexible(), spacing: 12)
//                     ], spacing: 12) {
//                         ForEach(activeHabits.sorted(by: { habit1, habit2 in
//                             let stats1 = getCompletionStats(for: habit1, period: selectedPeriod)
//                             let stats2 = getCompletionStats(for: habit2, period: selectedPeriod)
//                             return stats1.completed > stats2.completed
//                         })) { habit in
//                             RepositoryHabitCard(
//                                 habit: habit,
//                                 period: .month,
//                                 colorScheme: colorScheme
//                             )
//                         }
//                     }
//                     .padding(.horizontal)
//                 }
//                 .padding(.vertical)
//             case .month:
//                 MonthCalendarView(habits: activeHabits, colorScheme: colorScheme)
//             }
//         }
//     }
// }
