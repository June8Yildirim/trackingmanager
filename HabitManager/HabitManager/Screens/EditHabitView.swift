//
//  EditHabitView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation


struct EditHabitView: View {
    @Bindable var habit: Habit
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var name: String
    @State private var description: String
    @State private var selectedCategory: HabitCategory
    @State private var selectedFrequency: HabitFrequency
    @State private var selectedType: HabitType
    @State private var targetValue: Int
    @State private var unit: String
    @State private var selectedIcon: String
    @State private var selectedColor: Color
    @State private var reminderTime: Date
    @State private var isReminderEnabled: Bool
    @State private var notes: String
    
    @State private var showingIconPicker = false
    @State private var showingColorPicker = false
    
    init(habit: Habit) {
        self.habit = habit
        self._name = State(initialValue: habit.name)
        self._description = State(initialValue: habit.habitDescription ?? "")
        self._selectedCategory = State(initialValue: habit.category)
        self._selectedFrequency = State(initialValue: habit.frequency)
        self._selectedType = State(initialValue: habit.type)
        self._targetValue = State(initialValue: habit.targetValue)
        self._unit = State(initialValue: habit.unit ?? "")
        self._selectedIcon = State(initialValue: habit.icon)
        self._selectedColor = State(initialValue: habit.swiftUIColor)
        self._reminderTime = State(initialValue: habit.reminderTime ?? Date())
        self._isReminderEnabled = State(initialValue: habit.isReminderEnabled)
        self._notes = State(initialValue: habit.notes ?? "")
    }
    
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        targetValue > 0
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Habit Name", text: $name)
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }
                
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
                        
                        TextField("Unit (e.g., minutes, glasses)", text: $unit)
                    }
                }
                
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
                        }
                    }
                }
                
                Section("Reminders") {
                    Toggle("Enable Reminder", isOn: $isReminderEnabled)
                    
                    if isReminderEnabled {
                        DatePicker("Reminder Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
                
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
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
    
 
    private func saveChanges() {
        habit.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.habitDescription = description.isEmpty ? nil : description
        habit.category = selectedCategory
        habit.type = selectedType
        habit.targetValue = targetValue
        habit.unit = unit.isEmpty ? nil : unit
        habit.icon = selectedIcon
        habit.colorHex = selectedColor.hexToString
        habit.reminderTime = isReminderEnabled ? reminderTime : nil
        habit.isReminderEnabled = isReminderEnabled
        habit.notes = notes.isEmpty ? nil : notes
        habit.updatedAt = Date()
        
        try? modelContext.save()
        dismiss()
    }
}


