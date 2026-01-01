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
    let moods: [Mood]
    let period: ReportView.TimePeriod
    
    private var chartData: [(date: Date, value: Int)] {
        let periodInterval = ReportViewUtils.getPeriodDates(for: period)
        
        return moods.filter { periodInterval.contains($0.moodDate) }
            .sorted { $0.moodDate < $1.moodDate }
            .map { mood -> (Date, Int) in
                return (mood.moodDate, MoodUtils.moodValue(for: mood.moodType))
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
                            Text(MoodUtils.getMoodEmoji(for: intValue))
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
