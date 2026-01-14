//
//  MoodTrendChart.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData
import Charts

struct MoodTrendChart: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    let period: ReportScreen.TimePeriod
    
    private var chartData: [(date: Date, value: Int)] {
        let periodInterval = ReportViewUtils.getPeriodDates(for: period)
        
        return moods.filter { periodInterval.contains($0.moodDate) }
            .sorted { $0.moodDate < $1.moodDate }
            .map { mood -> (Date, Int) in
                let value: Int = {
                    switch mood.moodType.category {
                    case .positive:
                        switch mood.moodType {
                        case .ecstatic, .excited: return 5
                        case .happy, .loved, .proud, .grateful: return 4
                        default: return 4
                        }
                    case .neutral:
                        return 3
                    case .negative:
                        return 2
                    }
                }()
                return (mood.moodDate, value)
            }
    }
    
    var body: some View {
        if #available(iOS 16.0, *) {
            Chart {
                ForEach(chartData, id: \.date) { data in
                    LineMark(
                        x: .value("Date", data.date),
                        y: .value("Mood", data.value)
                    )
                    .foregroundStyle(.pink)
                    .interpolationMethod(.catmullRom)
                    
                    PointMark(
                        x: .value("Date", data.date),
                        y: .value("Mood", data.value)
                    )
                    .foregroundStyle(.pink)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: [1, 2, 3, 4, 5]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let intValue = value.as(Int.self) {
                            let emoji: String = {
                                switch intValue {
                                case 5: return "😄"
                                case 4: return "😊"
                                case 3: return "😐"
                                case 2: return "😔"
                                default: return "😢"
                                }
                            }()
                            Text(emoji)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: period == .week ? .day : period == .month ? .day : .month)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
        } else {
            VStack {
                Text("Chart requires iOS 16+")
                    .foregroundColor(.secondary)
            }
        }
    }
}

