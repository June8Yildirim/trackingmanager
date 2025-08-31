//
//  NewHabitCreation.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-25.
//

import SwiftData
import SwiftUI

struct NewHabitCreation: View {
    @Environment(\.modelContext) private var context
    @Environment(Toaster.self) private var toaster
    @Environment(Theme.self) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var habitName: String = ""
    @State private var note: String = ""
    @State private var selectedIcon: String = "moon"
    @State private var selectedColor: Color = .blue
    @State private var repeatingFrequency: RepeatingFrequency = .daily
    @State private var priority: HabitPriority = .medium
    @State private var category: GoalCategory = .education
    @State private var repeatDaily: Weekdays = .monday
    @State private var dayPart: TimeOfDays = .morning
    @State private var allDay: Bool = true
    @State private var endHabitOn: Bool = false
    @State private var setReminder: Bool = false
    @State private var isVisibleIconGrid: Bool = false
    @State private var isVisibleEndingDate: Bool = false
    @State private var isVisibleSetReminder: Bool = false
    @State private var selectedScheduleTime: Date = Date()
    @State private var selectedHabitEndignDate: Date = Date()
    @State private var selectedHabitRemindingDate: Date = Date()
    @State private var selectedDays: Set<String> = []
    var body: some View {

        VStack {
            Text("New Habit Creation")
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
                    saveNewHabit()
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
                    ColorPicker("Color", selection: $selectedColor)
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
                    Picker("Repeating Times", selection: $repeatingFrequency) {
                        ForEach(RepeatingFrequency.newHabitCases, id: \.self) {
                            freq in
                            Text(freq.name)
                                .tag(freq)
                        }
                    }
                    .pickerStyle(.segmented)
                    GradientCardViewStyle {
                        SelectDayFromWeek(selectedDays: $selectedDays)
                    }
                    .padding(.horizontal, 10)
                    StyledDatePickerElement(
                        selectedDate: $selectedScheduleTime,
                        title: "Occurence Time",
                        styleDate: .graphical,
                        displayingComponents: [.hourAndMinute]
                    )
                    GradientCardViewStyle {
                        Picker("Day's Part", selection: $dayPart) {
                            ForEach(TimeOfDays.allCases, id: \.self) { day in
                                Text(day.name)
                            }
                        }
                        .pickerStyle(.segmented)
                    }.padding(.horizontal, 10)

                    GradientCardViewStyle {
                        ToggleSwitch(
                            isOn: $isVisibleEndingDate,
                            title: "End Habit On"
                        )
                    }.padding(.horizontal, 10)
                    if isVisibleEndingDate {
                        StyledDatePickerElement(
                            selectedDate: $selectedHabitEndignDate,
                            title: "Ending Day",
                            styleDate: .graphical
                        )
                    }
                    GradientCardViewStyle {
                        ToggleSwitch(
                            isOn: $isVisibleSetReminder,
                            title: "Set Reminder"
                        )
                    }.padding(.horizontal, 10)
                    if isVisibleSetReminder {
                        StyledDatePickerElement(
                            selectedDate: $selectedHabitRemindingDate,
                            title: "Reminder Day",
                            styleDate: .compact
                        )
                    }
                    CustomTextField(
                        placeholder: "Habit Note",
                        field: $note
                    )
                }
            }
        }
        .background(Color.backgroundPrimary(for: colorScheme))
        .overlay {
            if isVisibleIconGrid {
                IconGridPicker(
                    selectedIcon: $selectedIcon,
                    isVisible: $isVisibleIconGrid
                )
            }
        }
    }

    func createTime(selectedScheduleTime: Date) -> Date {
        var components = DateComponents()
        var hour: Int {
            Calendar.current.component(.hour, from: selectedScheduleTime)
        }

        var minute: Int {
            Calendar.current.component(.minute, from: selectedScheduleTime)
        }

        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? Date()
    }
    private func saveNewHabit() {
        // Create the main Habit
        let newHabit = Habit(
            title: habitName,
            icon: selectedIcon,
            note: note,
            color: selectedColor.toHexString,  // Use hex conversion
            startDate: Date(),
            endDate: isVisibleEndingDate ? selectedHabitEndignDate : nil,
            repeatFrequency: repeatingFrequency,
            category: category,  // Assuming category is already HabitCategory enum
            priority: priority,  // Assuming priority is already GoalPriority enum
            timeOfDay: dayPart
        )

        // Create and associate Schedule
        let schedule = ScheduleHabit(
            scheduledTime: createTime(
                selectedScheduleTime: selectedScheduleTime
            ),
            endDate: isVisibleEndingDate ? selectedHabitEndignDate : nil, timeOfDay: dayPart,  // Use rawValue if it's an enum
            selectedDays: Array(selectedDays)
        )
        newHabit.schedules.append(schedule)

        // Create and associate Reminder if needed
        if setReminder {
            let reminder = ReminderHabit(
                reminderTime: selectedHabitRemindingDate,
                isActive: true
            )
            newHabit.reminders.append(reminder)
        }

        // Create initial daily status for today
        let todayStatus = DailyHabitStatus(
            date: Date(),
            status: .active,  // New habit starts as active
            habit: newHabit
        )
        newHabit.dailyStatuses.append(todayStatus)

        do {
            context.insert(newHabit)
            try context.save()

            print("Habit added successfully: \(newHabit.title)")
            dismiss()

            toaster.createToaster(
                head: "Creation Successful",
                msg: "Habit '\(habitName)' Created Successfully",
                toasttype: .success
            )

        } catch {
            print("Error saving habit: \(error.localizedDescription)")
            toaster.createToaster(
                head: "Creation Failed",
                msg: "Failed to create habit: \(error.localizedDescription)",
                toasttype: .error
            )
        }
    }
   
}

#Preview {
    let container = try! ModelContainer(
        for: Habit.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    NewHabitCreation()
        .environment(Theme())
        .environment(\.colorScheme, .dark)
        .modelContainer(for: [Habit.self])
}
