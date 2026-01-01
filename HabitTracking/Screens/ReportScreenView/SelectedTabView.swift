// //
// //  SelectedTabView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //

// import SwiftUI

// struct SelectedTabView2: View {
//     let selectedPeriod:
//     let activeHabits: [Habit]
//     let colorScheme: ColorScheme
    
//     return(
        
//         // Period-specific views
//         Group {
//             switch selectedPeriod {
//             case .week:
//                 WeekCalendarView(habits: activeHabits, colorScheme: colorScheme)
//             case .month:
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
//                             let stats1 = getCompletionStats(for: habit1)
//                             let stats2 = getCompletionStats(for: habit2)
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
//             case .year:
//                 MonthCalendarView(habits: activeHabits, colorScheme: colorScheme)
//             }
//         }
//     )
// }
