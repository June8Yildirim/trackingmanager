//
//  AddHabit.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftData
import SwiftUI
import Foundation

struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var description = ""
    @State private var selectedCategory: HabitCategory = .other
    @State private var selectedFrequency: HabitFrequency = .daily
    @State private var selectedType: HabitType = .boolean
    @State private var targetValue = 1
    @State private var unit = ""
    @State private var selectedIcon = "checkmark.circle.fill"
    @State private var selectedColor: Color = .blue
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var reminderTime = Date()
    @State private var isReminderEnabled = false
    @State private var notes = ""
    
    // Custom frequency settings
    @State private var selectedWeekDays: Set<WeekDay> = []
    @State private var monthlyDay = 1
    
    @State private var showingIconPicker = false
    @State private var showingColorPicker = false
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        targetValue > 0
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Basic Information Section
                Section("Basic Information") {
                    TextField("Habit Name", text: $name)
                        .textFieldStyle(.roundedBorder)
                    
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }
                
                // Category and Type Section
                // TODO: Add some logic to track habit type
                Section("Category & Type") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(category)
                        }
                    }
                    
                    Picker("Tracking Type", selection: $selectedType) {
                        ForEach(HabitType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }
                
                // Target and Measurement Section
                if selectedType != .boolean {
                    Section("Target & Measurement") {
                        HStack {
                            Text("Target")
                            Spacer()
                            Stepper(value: $targetValue, in: 1...999) {
                                Text("\(targetValue)")
                                    .fontWeight(.medium)
                            }
                        }
                        
                        if selectedType == .numeric || selectedType == .duration {
                            TextField("Unit (e.g., minutes, glasses)", text: $unit)
                        }
                    }
                }
                
                // Frequency Section
                Section("Frequency") {
                    Picker("Frequency", selection: $selectedFrequency) {
                        ForEach(HabitFrequency.allCases, id: \.self) { frequency in
                            Text(frequency.displayName).tag(frequency)
                        }
                    }
                    
                    if selectedFrequency == .weekly {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select Days")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                                ForEach(WeekDay.allCases, id: \.self) { day in
                                    Button(action: {
                                        if selectedWeekDays.contains(day) {
                                            selectedWeekDays.remove(day)
                                        } else {
                                            selectedWeekDays.insert(day)
                                        }
                                    }) {
                                        Text(day.shortName)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .padding(8)
                                            .background(selectedWeekDays.contains(day) ? selectedColor : Color(.systemGray5))
                                            .foregroundColor(selectedWeekDays.contains(day) ? .white : .primary)
                                            .cornerRadius(8)
                                    }
                                }
                            }
                        }
                    }
                    
                    if selectedFrequency == .monthly {
                        HStack {
                            Text("Day of Month")
                            Spacer()
                            Stepper(value: $monthlyDay, in: 1...31) {
                                Text("\(monthlyDay)")
                                    .fontWeight(.medium)
                            }
                        }
                    }
                }
                
                // Customization Section
                Section("Customization") {
                    HStack {
                        Text("Icon")
                        Spacer()
                        Button(action: { showingIconPicker = true }) {
                            Image(systemName: selectedIcon)
                                .foregroundColor(selectedColor)
                                .font(.title2)
                                .padding(8)
                                .background(selectedColor.opacity(0.2))
                                .cornerRadius(8)
                        }
                    }
                    
                    HStack {
                        Text("Color")
                        Spacer()
                        Button(action: { showingColorPicker = true }) {
                            Circle()
                                .fill(selectedColor)
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Circle()
                                        .stroke(Color(.systemGray4), lineWidth: 1)
                                )
                        }
                    }
                }
                
                // Reminder Section
                Section("Reminders") {
                    Toggle("Enable Reminder", isOn: $isReminderEnabled)
                    
                    if isReminderEnabled {
                        DatePicker("Reminder Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
                
                // Schedule Section
                Section("Schedule") {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End Date", selection: $endDate, displayedComponents: .date) //TODO: if there is a regular should has an end date
                }
                
                // Notes Section
                Section("Notes") {
                    TextField("Additional notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveHabit()
                    }
                    .disabled(!isFormValid)
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showingIconPicker) {
                IconPickerView(selectedIcon: $selectedIcon)
            }
            .sheet(isPresented: $showingColorPicker) {
                ColorPickerView(selectedColor: $selectedColor)
            }
        }
    }
    
    private func saveHabit() {
        let habit = Habit(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            habitDescription: description,
            category: selectedCategory,
            frequency: selectedFrequency,
            type: selectedType,
            targetValue: targetValue,
            unit: unit.isEmpty ? nil : unit,
            colorHex: selectedColor.hexToString,
            icon: selectedIcon,
            startDate: startDate
        )
        
        // Set custom frequency settings
        if selectedFrequency == .weekly && !selectedWeekDays.isEmpty {
            habit.customFrequencyDays = Array(selectedWeekDays)
        }
        
        if selectedFrequency == .monthly {
            habit.monthlyDay = monthlyDay
        }
        
        // Set reminder
        if isReminderEnabled {
            habit.reminderTime = reminderTime
            habit.isReminderEnabled = true
        }
        
        // Set notes
        if !notes.isEmpty {
            habit.notes = notes
        }
        
        modelContext.insert(habit)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save habit: \(error)")
        }
    }
}

#Preview("Add Habit") {
    let container = ModelContainer.habitTrackerContainer
    
    return AddHabitView()
        .modelContainer(container)
}
