//
//  NewHabitCreation.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-25.
//

import SwiftUI

struct NewTask: View {
    @Environment(Theme.self) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var habitName: String = ""
    @State private var selectedIcon: String = "moon"
    @State private var color: Color = .blue
    @State private var repeatingFrequent: RepeatingFrequency = .daily
    @State private var repeatDaily: Weekdays = .monday
    @State private var dayPart: TimeOfDays = .morning
    @State private var allDay: Bool = true
    @State private var endHabitOn: Bool = false
    @State private var setReminder: Bool = false
    @State private var isVisibleIconGrid: Bool = false
    @State private var isVisibleEndingDate: Bool = false
    @State private var isVisibleSetReminder: Bool = false
    @State private var selectedDueDate: Date = Date()
    @State private var selectedReminderDate: Date = Date()
    @State private var selectedDays: Set<String> = []
    var body: some View {

        VStack {  Text("New Task Creation")
                .viewHeader(for: colorScheme)
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    Label("Cancel", systemImage: "circle.badge.xmark")
                        .labelStyle(TrailingIconLabelStyle())
                }
                .buttonStyle(RectButtonStyle())

                Spacer()
                Button(action: {
                }) {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .labelStyle(TrailingIconLabelStyle())
                }
                .buttonStyle(RectButtonStyle())
            }
            .padding(.horizontal, 30)

            ScrollView {
                VStack {
                    CustomTextField(
                        placeholder: "Habit Name",
                        field: $habitName
                    )
                    ColorPicker("Color", selection: $color)
                    //                        IconGridPicker(selectedIcon: $iconName)
                    VStack {
                        HStack {
                            Text("Icon")
                            Spacer()
                            Button(action: {
                                isVisibleIconGrid.toggle()
                            }) {
                                Text("View All ->>")
                            }

                        }
                        HStack {
                            ForEach(habitIcons.prefix(7), id: \.self) {
                                icon in

                                Button(action: {
                                    selectedIcon = icon
                                }) {
                                    Image(systemName: icon)
                                        .frame(width: 30, height: 30)
                                }
                                .buttonStyle(.plain)
                                Spacer()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    ToggleSwitch(
                        isOn: $isVisibleEndingDate,
                        title: "Today \(Date().formattedDate)"
                    )
                    if isVisibleEndingDate {
                        StyledDatePickerElement(
                            selectedDate: $selectedDueDate,
                            title: "Ending Day",
                            styleDate: .graphical
                        )
                    }
                    
                  
                    Picker("Day's Part", selection: $dayPart) {
                        ForEach(TimeOfDays.allCases, id: \.self) { day in
                            Text(day.name)
                        }
                    }
                    .pickerStyle(.segmented)
                  
                    ToggleSwitch(
                        isOn: $isVisibleSetReminder,
                        title: "Set Reminder"
                    )
                    if isVisibleSetReminder {
                        StyledDatePickerElement(
                            selectedDate: $selectedReminderDate,
                            title: "Reminder Day",
                            styleDate: .graphical
                        )
                    }
                }
            }
        }
        .overlay {
            if isVisibleIconGrid {
                IconGridPicker(
                    selectedIcon: $selectedIcon,
                    isVisible: $isVisibleIconGrid
                )
            }
        }
    }
}
