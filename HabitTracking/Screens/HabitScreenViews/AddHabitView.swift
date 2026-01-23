//
//  AddHabitView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    var habit: Habit?
    
    @State private var name:String
    @State private var description:String
    @State private var selectedCategory: HabitCategory
    @State private var selectedFrequency: HabitFrequency
    @State private var selectedType: HabitType
    @State private var targetValue:Int
    @State private var unit:String
    @State private var selectedColor:String
    @State private var icon:String
    
    init(habit: Habit? = nil) {
        self.habit = habit
        
        if let habit = habit {
            // Initialize State with existing habit data
            _name = State(initialValue: habit.name)
            _description = State(initialValue: habit.habitDescription ?? "")
            _selectedCategory = State(initialValue: habit.category)
            _selectedFrequency = State(initialValue: habit.frequency)
            _selectedType = State(initialValue: habit.type)
            _targetValue = State(initialValue: habit.targetValue)
            _unit = State(initialValue: habit.unit ?? "")
            _selectedColor = State(initialValue: habit.colorHex)
            _icon = State(initialValue: habit.icon)
        } else {
            // Default values for a new habit are already defined in the property declarations,
            // but we ensure the underlying State is initialized.
            _name = State(initialValue: "")
            _description = State(initialValue: "")
            _selectedCategory = State(initialValue: .other)
            _selectedFrequency = State(initialValue: .daily)
            _selectedType = State(initialValue: .boolean)
            _targetValue = State(initialValue: 1)
            _unit = State(initialValue: "")
            _selectedColor = State(initialValue: "#007AFF")
            _icon = State(initialValue: "checkmark.circle.fill")
        }
    }
    
    let colors = ["#007AFF", "#FF3B30", "#34C759", "#FF9500", "#5856D6", "#FF2D55", "#5AC8FA", "#AF52DE"]
//    let icons = ["checkmark.circle.fill", "heart.fill", "star.fill", "bolt.fill", "flame.fill", "drop.fill", "figure.run", "book.fill"]
//
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Habit Name", text: $name)
                    TextField("Description (Optional)", text: $description)
                }
                
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                }
                
                Section("Frequency") {
                    Picker("Frequency", selection: $selectedFrequency) {
                        ForEach(HabitFrequency.allCases, id: \.self) { frequency in
                            Text(frequency.displayName).tag(frequency)
                        }
                    }
                }
                
                Section("Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(HabitType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }
                
                if selectedType != .boolean {
                    Section("Target") {
                        Stepper("Target: \(targetValue)", value: $targetValue, in: 1...1000)
                        if selectedType != .boolean {
                            TextField("Unit (e.g., minutes, glasses)", text: $unit)
                        }
                    }
                }
                
                Section("Appearance") {
                    Picker("Color", selection: $selectedColor) {
                        ForEach(ColorAssets.colors) { habitColor in
                            HStack {
                                Circle()
                                    .fill(Color(hex: habitColor.hex))
                                    .frame(width: 20, height: 20)
                                Text(habitColor.id)
                            }
                            .tag(habitColor.id)
                        }
                    }
                    
                    Picker("Icon", selection: $icon) {
                        ForEach(IconAssets.icons) {asset in
                            HStack {
                                Image(systemName: asset.icon)
                                Text(asset.name)
                            }
                            .tag(asset.name)
                        }
                    }
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            .background(Color.backgroundPrimary(for: colorScheme))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHabit()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveHabit() {
           if let existingHabit = habit {
               // Update existing habit
               existingHabit.name = name
               existingHabit.habitDescription = description.isEmpty ? nil : description
               existingHabit.category = selectedCategory
               existingHabit.frequency = selectedFrequency
               existingHabit.type = selectedType
               existingHabit.targetValue = targetValue
               existingHabit.unit = unit.isEmpty ? nil : unit
               existingHabit.colorHex = selectedColor
               existingHabit.icon = icon
           } else {
               // Create new habit
               let newHabit = Habit(
                   name: name,
                   habitDescription: description.isEmpty ? nil : description,
                   category: selectedCategory,
                   frequency: selectedFrequency,
                   type: selectedType,
                   targetValue: targetValue,
                   unit: unit.isEmpty ? nil : unit,
                   colorHex: selectedColor,
                   icon: icon
               )
               newHabit.status = .active
               modelContext.insert(newHabit)
           }
           dismiss()
       }
}

 
#Preview {
    var selectedHabit = Habit(
        name: "Gym Workout",
        habitDescription: "Strength training and cardio at the gym",
        category: .fitness,
        frequency: .weekly,
        type: .periodic,
        targetValue: 3,
        unit: "days",
        colorHex: "#FF6B6B",
        icon: "figure.strengthtraining.traditional",
        startDate: Date().addingTimeInterval(-7 * 24 * 60 * 60) // Started 1 week ago
    )
    AddHabitView(habit: selectedHabit).modelContainer(ModelContainer.previewContainer())

}
