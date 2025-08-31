//
//  SelectDayFromWeek.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-29.
//
import SwiftUI
import Foundation

struct SelectDayFromWeek: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var selectedDays: Set<String>
    @State var allDay: Bool = true

    var body: some View {

        VStack {
            HStack {
                Text("On These days")
                Spacer()
                Checkbox(isChecked: $allDay)
                    .onChange(of: allDay) {
                        oldValue,
                        newValue in
                        if newValue {
                            // Select all days when "All Days" is checked
                            selectedDays = Set(
                                Weekdays.allCases.map {
                                    $0.rawValue
                                }
                            )
                        } else {
                            // Clear selection when "All Days" is unchecked
                            selectedDays = []
                        }
                    }
            }

            HStack {
                ForEach(Weekdays.allCases, id: \.self) { day in
                    Button(action: {
                        toggleDaySelection(day.name)
                        // If all days are manually selected, check "All Days"
                        if selectedDays.count
                            == Weekdays.allCases.count
                        {
                            allDay = true
                        } else if allDay {
                            // If "All Days" was checked but user deselected one day, uncheck it
                            allDay = false
                        }
                    }) {
                        Text(day.name)
                            .font(.caption)
                            .padding(8)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(
                                    cornerRadius: 8
                                )
                                .fill(
                                    selectedDays.contains(
                                        day.name
                                    ) ? Color.pine : Color.basil
                                )
                            )
                            .overlay(
                                RoundedRectangle(
                                    cornerRadius: 8
                                )
                                .stroke(
                                    selectedDays.contains(
                                        day.name
                                    )
                                        ? Color.forest
                                        : Color.pistachio,
                                    lineWidth: 1.5
                                )
                            )
                            .foregroundColor(
                                selectedDays.contains(
                                    day.rawValue
                                )
                                    ? Color.textPrimary(
                                        for: colorScheme
                                    )
                                    : Color.textSecondary(
                                        for: colorScheme
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 20)

    }
    // Toggle day selection
    private func toggleDaySelection(_ day: String) {
        if selectedDays.contains(day) {
            selectedDays.remove(day)
        } else {
            selectedDays.insert(day)
        }
    }

    // Select all days
    private func selectAllDays() {
        selectedDays = Set(Weekdays.allCases.map { $0.name })
        allDay = true
    }

    // Deselect all days
    private func deselectAllDays() {
        selectedDays = []
        allDay = false
    }

    // Check if all days are selected
    private var allDaysSelected: Bool {
        selectedDays.count == Weekdays.allCases.count
    }
}
