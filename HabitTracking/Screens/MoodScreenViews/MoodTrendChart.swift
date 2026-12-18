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

    private var points: [MoodInsights.DayPoint] {
        MoodInsights(moods: moods, habits: [], period: ReportViewUtils.getPeriodDates(for: period)).points
    }

    var body: some View {
        let points = points
        let hasNotes = points.contains { $0.noteScore != nil }

        VStack(alignment: .leading, spacing: 8) {
            if points.isEmpty {
                Text("No moods logged in this period yet")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Chart {
                    ForEach(points) { point in
                        LineMark(
                            x: .value("Date", point.date, unit: .day),
                            y: .value("Score", point.moodScore),
                            series: .value("Series", "Mood")
                        )
                        .foregroundStyle(by: .value("Series", "Mood"))
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("Date", point.date, unit: .day),
                            y: .value("Score", point.moodScore)
                        )
                        .foregroundStyle(by: .value("Series", "Mood"))
                    }

                    ForEach(points.filter { $0.noteScore != nil }) { point in
                        LineMark(
                            x: .value("Date", point.date, unit: .day),
                            y: .value("Score", point.noteScore ?? 3),
                            series: .value("Series", "Notes")
                        )
                        .foregroundStyle(by: .value("Series", "Notes"))
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 3]))
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartForegroundStyleScale([
                    // The mood line leads in the accent; the notes line sits behind it in grey.
                    "Mood": Color.accent,
                    "Notes": Color.gray.opacity(0.5)
                ])
                .chartLegend(hasNotes ? .visible : .hidden)
                .chartYScale(domain: 0.5...5.5)
                .chartYAxis {
                    AxisMarks(position: .leading, values: [1, 2, 3, 4, 5]) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let intValue = value.as(Int.self) {
                                Text(MoodType.emoji(forScore: Double(intValue)))
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: period == .year ? .month : .day,
                                              count: period == .month ? 5 : 1)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: period == .year
                                       ? .dateTime.month(.abbreviated)
                                       : .dateTime.month().day())
                    }
                }
            }
        }
    }
}
