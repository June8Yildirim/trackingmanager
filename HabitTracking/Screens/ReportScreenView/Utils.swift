// //
// //  Utils.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //
// import SwiftUI
// import Foundation
// import SwiftData
// import Charts

//  func getPeriodDates(for period: TimePeriod) -> DateInterval {
//     let calendar = Calendar.current
//     let now = Date()
    
//     switch period {
//     case .week:
//         return calendar.dateInterval(of: .weekOfYear, for: now) ?? DateInterval(start: now, end: now)
//     case .month:
//         return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
//     case .year:
//         return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
//     }
// }

//  func getMoodEmoji(for value: Double) -> String {
//     switch value {
//     case 4.5...5.0: return "😄"
//     case 3.5..<4.5: return "😊"
//     case 2.5..<3.5: return "😐"
//     case 1.5..<2.5: return "😔"
//     default: return "😢"
//     }
// }

//  func getMoodDescription(for value: Double) -> String {
//     switch value {
//     case 4.5...5.0: return "Very Happy"
//     case 3.5..<4.5: return "Happy"
//     case 2.5..<3.5: return "Neutral"
//     case 1.5..<2.5: return "Sad"
//     default: return "Very Sad"
//     }
// }

//  func getCompletionStats(for habit: Habit) -> (completed: Int, expected: Int, rate: Double) {
//     let period = getPeriodDates(for: selectedPeriod)
//     let expected = habit.getExpectedCompletions(for: period)
//     let completed = habit.completions.filter { completion in
//         period.contains(completion.date) && completion.status == .completed
//     }.count
    
//     let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
    
//     return (completed, expected, rate)
// }
