//
//  FocusStatsScreen.swift
//  HabitTracking
//
//  Focus totals, streak, the last 7 days, time per habit and recent sessions with their notes.
//

import SwiftUI
import Charts

struct FocusStatsScreen: View {
    private let history = FocusHistory.shared

    var body: some View {
        Group {
            if history.records.isEmpty {
                ContentUnavailableView(
                    "No Focus Sessions Yet",
                    systemImage: "timer",
                    description: Text("Finish a focus session and your time shows up here.")
                )
            } else {
                list
            }
        }
        .navigationTitle("Focus Stats")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var list: some View {
        List {
            Section {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    tile("Today", FocusFormat.duration(history.todaySeconds), icon: "clock")
                    tile("Last 7 days", FocusFormat.duration(history.weekSeconds), icon: "calendar")
                    tile("Streak", "\(history.streak) \(history.streak == 1 ? "day" : "days")", icon: "flame.fill")
                    tile("Sessions", "\(history.records.count)", icon: "checkmark.circle")
                }
                .padding(.vertical, 4)
            }

            Section("Last 7 days") {
                let days = history.dailyMinutes(days: 7)
                Chart(days, id: \.day) { item in
                    BarMark(
                        x: .value("Day", item.day, unit: .day),
                        y: .value("Minutes", item.minutes)
                    )
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) {
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
                .chartYAxisLabel("min")
                .frame(height: 180)
                .padding(.vertical, 8)
                .accessibilityLabel("Focus minutes for the last 7 days")
            }

            let byHabit = history.weekMinutesByHabit
            if !byHabit.isEmpty {
                Section("Last 7 days by habit") {
                    ForEach(byHabit, id: \.name) { item in
                        LabeledContent(item.name, value: FocusFormat.duration(item.minutes * 60))
                    }
                }
            }

            Section("Recent sessions") {
                let recent = Array(history.records.prefix(50))
                ForEach(recent) { record in
                    sessionRow(record)
                }
                .onDelete { offsets in
                    history.delete(ids: Set(offsets.map { recent[$0].id }))
                }
            }
        }
    }

    private func tile(_ title: String, _ value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func sessionRow(_ record: FocusRecord) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(record.habitName ?? "Focus")
                    .font(.body.weight(.medium))
                Spacer()
                Text(FocusFormat.duration(record.seconds))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Text(record.end.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.secondary)
            if let note = record.note {
                Text(note)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    NavigationStack { FocusStatsScreen() }
}
