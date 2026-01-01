// //
// //  HabitCompletionChart.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2026-01-01.
// //


// import SwiftUI
// import SwiftData
// import Charts

// struct HabitCompletionChart2: View {
//     let habits: [Habit]
//     let period: ReportView.TimePeriod
    
//     @Environment(\.colorScheme) private var colorScheme
//     @State private var cachedChartData: [(day: Date, count: Int)] = []
//     @State private var cacheKey: String = ""
    
//     private var chartData: [(day: Date, count: Int)] {
//         let newKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + $1.completions.count })"
//         if newKey != cacheKey {
//             updateChartCache()
//         }
//         return cachedChartData
//     }
    
//     private func updateChartCache() {
//         let calendar = Calendar.current
//         let periodInterval = getPeriodDates(for: period)
        
//         // Pre-filter completions for better performance
//         let allCompletions = habits.flatMap { habit in
//             habit.completions.filter { $0.status == .completed }
//                 .map { calendar.startOfDay(for: $0.date) }
//         }
        
//         // Group by date
//         var completionCounts: [Date: Int] = [:]
//         for date in allCompletions {
//             completionCounts[date, default: 0] += 1
//         }
        
//         var data: [(Date, Int)] = []
//         var currentDate = periodInterval.start
        
//         // Limit iterations for year view to avoid too many days
//         let maxDays = period == .year ? 52 : Int(periodInterval.duration / 86400) // 52 weeks for year
//         var dayCount = 0
        
//         while currentDate <= periodInterval.end && dayCount < maxDays {
//             let dayStart = calendar.startOfDay(for: currentDate)
//             let count = completionCounts[dayStart] ?? 0
//             data.append((dayStart, count))
            
//             let increment = period == .year ? 7 : 1 // Weekly for year, daily for others
//             currentDate = calendar.date(byAdding: .day, value: increment, to: currentDate) ?? currentDate
//             dayCount += increment
//         }
        
//         cachedChartData = data
//         cacheKey = "\(period.rawValue)-\(habits.map { $0.id.uuidString }.joined())-\(habits.reduce(0) { $0 + $1.completions.count })"
//     }
    
//     var body: some View {
//         if #available(iOS 16.0, *) {
//             Chart {
//                 ForEach(chartData, id: \.day) { data in
//                     LineMark(
//                         x: .value("Day", data.day, unit: .day),
//                         y: .value("Completions", data.count)
//                     )
//                     .foregroundStyle(.blue)
//                     .interpolationMethod(.catmullRom)
                    
//                     AreaMark(
//                         x: .value("Day", data.day, unit: .day),
//                         y: .value("Completions", data.count)
//                     )
//                     .foregroundStyle(
//                         LinearGradient(
//                             colors: [.blue.opacity(0.3), .blue.opacity(0.0)],
//                             startPoint: .top,
//                             endPoint: .bottom
//                         )
//                     )
//                     .interpolationMethod(.catmullRom)
//                 }
//             }
//             .chartXAxis {
//                 AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
//                     AxisGridLine()
//                     AxisValueLabel(format: .dateTime.month().day())
//                 }
//             }
//             .onAppear {
//                 updateChartCache()
//             }
//         } else {
//             VStack {
//                 Text("Chart requires iOS 16+")
//                     .foregroundColor(Color.textSecondary(for: colorScheme))
//             }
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