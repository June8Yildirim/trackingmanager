// //
// //  MoodTrendChart.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct MoodTrendChart2: View {
//     let moods: [Mood]
//     let period: ReportView.TimePeriod
    
//     private var chartData: [(date: Date, value: Int)] {
//         let periodInterval = getPeriodDates(for: period)
        
//         return moods.filter { periodInterval.contains($0.moodDate) }
//             .sorted { $0.moodDate < $1.moodDate }
//             .map { mood -> (Date, Int) in
//                 let value: Int
//                 switch mood.moodType {
//                 case .verySad: value = 1
//                 case .sad: value = 2
//                 case .neutral: value = 3
//                 case .happy: value = 4
//                 case .veryHappy: value = 5
//                 }
//                 return (mood.moodDate, value)
//             }
//     }
    
//     var body: some View {
//         if #available(iOS 16.0, *) {
//             Chart {
//                 ForEach(chartData, id: \.date) { data in
//                     LineMark(
//                         x: .value("Date", data.date),
//                         y: .value("Mood", data.value)
//                     )
//                     .foregroundStyle(.pink)
//                     .interpolationMethod(.catmullRom)
                    
//                     PointMark(
//                         x: .value("Date", data.date),
//                         y: .value("Mood", data.value)
//                     )
//                     .foregroundStyle(.pink)
//                 }
//             }
//             .chartYAxis {
//                 AxisMarks(position: .leading, values: [1, 2, 3, 4, 5]) { value in
//                     AxisGridLine()
//                     AxisValueLabel {
//                         if let intValue = value.as(Int.self) {
//                             Text(getMoodEmoji(for: intValue))
//                         }
//                     }
//                 }
//             }
//             .chartXAxis {
//                 AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
//                     AxisGridLine()
//                     AxisValueLabel(format: .dateTime.month().day())
//                 }
//             }
//         } else {
//             VStack {
//                 Text("Chart requires iOS 16+")
//                     .foregroundColor(.secondary)
//             }
//         }
//     }
    
//     private func getMoodEmoji(for value: Int) -> String {
//         switch value {
//         case 5: return "😄"
//         case 4: return "😊"
//         case 3: return "😐"
//         case 2: return "😔"
//         default: return "😢"
//         }
//     }
    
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
// }