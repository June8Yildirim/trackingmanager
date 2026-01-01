//
//  HabitListView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct HabitListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
    @State private var showingAddHabit = false
    
    private var today = Date()
    
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    private var habitsForToday: [Habit] {
        activeHabits.filter { habit in
            if habit.frequency == .weekly {
                // For weekly habits, show if scheduled for any day this week
                return isScheduledThisWeek(habit)
            } else {
                return habit.isScheduledForDate(today)
            }
        }
    }
    
    private var completedHabitsToday: [Habit] {
        habitsForToday.filter { habit in
            isCompletedToday(habit)
        }
    }
    
    private var incompleteHabitsToday: [Habit] {
        habitsForToday.filter { habit in
            !isCompletedToday(habit)
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                // Weekly habits section (if any)
                if hasWeeklyHabits {
                    Section {
                        ForEach(activeHabits.filter { $0.frequency == .weekly && isScheduledThisWeek($0) }) { habit in
                            WeeklyHabitRowView(habit: habit, today: today)
                        }
                    } header: {
                        Text("This Week")
                    }
                }
                
                // Incomplete habits for today
                if !incompleteHabitsToday.isEmpty {
                    Section {
                        ForEach(incompleteHabitsToday) { habit in
                            HabitRowView(habit: habit, date: today)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text("Today")
                    }
                }
                
                // Completed habits for today
                if !completedHabitsToday.isEmpty {
                    Section {
                        ForEach(completedHabitsToday) { habit in
                            HabitRowView(habit: habit, date: today)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text("Completed")
                    }
                }
                
                // Other active habits
                let otherHabits = activeHabits.filter { !habitsForToday.contains($0) }
                if !otherHabits.isEmpty {
                    Section {
                        ForEach(otherHabits) { habit in
                            HabitRowView(habit: habit, date: today)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text("Other Habits")
                    }
                }
            }
            .navigationTitle("My Habits")
            .scrollContentBackground(.hidden)
            .background(
                Group {
                    if colorScheme == .light {
                        Color.lightBackground
                    } else {
                        Color.darkBackground
                    }
                }
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddHabit = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
        }
    }
    
    private func isScheduledThisWeek(_ habit: Habit) -> Bool {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let weekEnd = calendar.dateInterval(of: .weekOfYear, for: today)?.end ?? today
        
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) {
                if habit.isScheduledForDate(date) {
                    return true
                }
            }
        }
        return false
    }
    
    private var hasWeeklyHabits: Bool {
        activeHabits.contains { $0.frequency == .weekly && isScheduledThisWeek($0) }
    }
    
    private func isCompletedToday(_ habit: Habit) -> Bool {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: today)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    private func deleteHabits(offsets: IndexSet) {
        withAnimation {
            var allHabits = incompleteHabitsToday + completedHabitsToday
            if hasWeeklyHabits {
                allHabits.append(contentsOf: activeHabits.filter { $0.frequency == .weekly && isScheduledThisWeek($0) })
            }
            
            for index in offsets {
                if index < allHabits.count {
                    modelContext.delete(allHabits[index])
                }
            }
        }
    }
}

struct WeeklyHabitRowView: View {
    let habit: Habit
    let today: Date
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    private var weekDays: [(date: Date, isCompleted: Bool, isToday: Bool)] {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        var days: [(date: Date, isCompleted: Bool, isToday: Bool)] = []
        
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: weekStart) {
                let dayStart = calendar.startOfDay(for: date)
                let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
                
                let isCompleted = habit.completions.contains { completion in
                    completion.status == .completed &&
                    completion.date >= dayStart &&
                    completion.date < dayEnd
                }
                
                let isToday = calendar.isDate(date, inSameDayAs: today)
                let isScheduled = habit.isScheduledForDate(date)
                
                if isScheduled {
                    days.append((date: date, isCompleted: isCompleted, isToday: isToday))
                }
            }
        }
        
        return days
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Habit header
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(habit.swiftUIColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: habit.icon)
                        .foregroundColor(habit.swiftUIColor)
                        .font(.title3)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    
                    if let description = habit.habitDescription {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .lineLimit(1)
                    }
                }
                
                Spacer()
            }
            
            // Week days
            HStack(spacing: 8) {
                ForEach(weekDays.indices, id: \.self) { index in
                    let dayInfo = weekDays[index]
                    let dayName = dayNameFormatter.string(from: dayInfo.date)
                    
                    VStack(spacing: 6) {
                        Text(dayName)
                            .font(.caption2)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                        
                        Button(action: {
                            toggleCompletion(for: dayInfo.date)
                        }) {
                            ZStack {
                                Circle()
                                    .fill(dayInfo.isCompleted ? habit.swiftUIColor : (dayInfo.isToday ? habit.swiftUIColor.opacity(0.2) : Color.secondaryBorderLight.opacity(0.3)))
                                    .frame(width: 36, height: 36)
                                
                                if dayInfo.isCompleted {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.white)
                                        .font(.caption)
                                        .fontWeight(.bold)
                                } else if dayInfo.isToday {
                                    Text("\(dayNumberFormatter.string(from: dayInfo.date))")
                                        .foregroundColor(habit.swiftUIColor)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                } else {
                                    Text("\(dayNumberFormatter.string(from: dayInfo.date))")
                                        .foregroundColor(Color.textSecondary(for: colorScheme))
                                        .font(.caption2)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 8)
        .listRowBackground(
            colorScheme == .light ? Color.lightBackground : Color.darkBackground
        )
    }
    
    private var dayNameFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }
    
    private var dayNumberFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }
    
    private func toggleCompletion(for date: Date) {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        let existingCompletion = habit.completions.first { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
        
        if let completion = existingCompletion {
            // Remove completion
            habit.completions.removeAll { $0.id == completion.id }
            habit.totalCompletions = max(0, habit.totalCompletions - 1)
            habit.totalAttempts = max(0, habit.totalAttempts - 1)
        } else {
            // Add completion
            let completion = HabitCompletion(
                habit: habit,
                date: date,
                value: habit.type == .boolean ? 1 : habit.targetValue,
                status: .completed,
                notes: nil,
                mood: nil
            )
            habit.completions.append(completion)
            habit.totalCompletions += 1
            habit.totalAttempts += 1
            if date >= dayStart && date < dayEnd && calendar.isDate(date, inSameDayAs: Date()) {
                habit.lastCompletedDate = Date()
            }
        }
        
        habit.updateStreak()
        try? modelContext.save()
    }
}

struct HabitRowView: View {
    let habit: Habit
    let date: Date
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    private var isCompleted: Bool {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return habit.completions.contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon and color
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title3)
            }
            
            // Habit info
            VStack(alignment: .leading, spacing: 8) {
                Text(habit.name)
                    .font(.headline)
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                
//                if let description = habit.habitDescription {
//                    Text(description)
//                        .font(.caption)
//                        .foregroundColor(Color.textSecondary(for: colorScheme))
//                        .lineLimit(1)
//                }
                
           
                
                HStack(spacing: 8) {
                    Label("\(habit.currentStreak)", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    
                    if habit.type != .boolean, let unit = habit.unit {
                        Text("\(habit.targetValue) \(unit)")
                            .font(.caption)
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                    }
                }
            }
            // Compact heatmap for this habit (last 30 days)
            HabitHeatmapView(habit: habit)
         
            
            // Completion button
            Button(action: toggleCompletion) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? habit.swiftUIColor : Color.primaryBorderLight.opacity(colorScheme == .dark ? 0.2 : 0.3))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: isCompleted ? "checkmark" : "plus")
                        .foregroundColor(isCompleted ? .white : Color.textSecondary(for: colorScheme))
                        .font(.headline)
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .opacity(isCompleted ? 0.7 : 1.0)
        .listRowBackground(
            colorScheme == .light ? Color.lightBackground : Color.darkBackground
        )
    }
    
    private func toggleCompletion() {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        if isCompleted {
            // Remove completion
            habit.completions.removeAll { completion in
                completion.status == .completed &&
                completion.date >= dayStart &&
                completion.date < dayEnd
            }
            habit.totalCompletions = max(0, habit.totalCompletions - 1)
            habit.totalAttempts = max(0, habit.totalAttempts - 1)
            habit.updateStreak()
        } else {
            // Add completion
            habit.completeToday()
        }
        
        try? modelContext.save()
    }
}

// MARK: - Habit Heatmap View

struct HabitHeatmapView: View {
    let habit: Habit
    @Environment(\.colorScheme) private var colorScheme
    
    private var heatmapData: [Bool] {
        let calendar = Calendar.current
        let now = Date()
        var data: [Bool] = []
        
        // Last 30 days
        for dayOffset in -29...0 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                let dayStart = calendar.startOfDay(for: date)
                let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
                
                let isCompleted = habit.completions.contains { completion in
                    completion.status == .completed &&
                    completion.date >= dayStart &&
                    completion.date < dayEnd
                }
                
                data.append(isCompleted)
            }
        }
        
        return data
    }
    
    var body: some View {
        let data = heatmapData
        let columns = 7 // 7 days per week
        
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: columns), spacing: 2) {
            ForEach(0..<data.count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(data[index] ? habit.swiftUIColor : Color.primaryBorderLight.opacity(colorScheme == .dark ? 0.15 : 0.2))
                    .frame(width: 8, height: 8)
            }
        }
    }
}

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
    @State private var selectedColor = "#007AFF"
    @State private var icon = "checkmark.circle.fill"
    
    let colors = ["#007AFF", "#FF3B30", "#34C759", "#FF9500", "#5856D6", "#FF2D55", "#5AC8FA", "#AF52DE"]
    let icons = ["checkmark.circle.fill", "heart.fill", "star.fill", "bolt.fill", "flame.fill", "drop.fill", "figure.run", "book.fill"]
    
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
                        ForEach(colors, id: \.self) { color in
                            HStack {
                                Circle()
                                    .fill(Color(hex: color))
                                    .frame(width: 20, height: 20)
                                Text(color)
                            }
                            .tag(color)
                        }
                    }
                    
                    Picker("Icon", selection: $icon) {
                        ForEach(icons, id: \.self) { iconName in
                            HStack {
                                Image(systemName: iconName)
                                Text(iconName)
                            }
                            .tag(iconName)
                        }
                    }
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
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
        let habit = Habit(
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
        habit.status = .active
        modelContext.insert(habit)
        dismiss()
    }
}

#Preview {
    HabitListView()
        .modelContainer(ModelContainer.previewContainer())
}
