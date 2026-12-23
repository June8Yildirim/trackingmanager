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
    @State private var isReminderEnabled: Bool
    @State private var reminderTime: Date
    @State private var timeOfDay: HabitTimeOfDay
    /// Weekly / custom habits: the days it's due. Empty = any day of the week.
    @State private var scheduleDays: Set<WeekDay>
    /// Monthly habits: the day of the month (1–31; short months use their last day).
    @State private var monthDay: Int
    @State private var tags: [String]
    @State private var newTag = ""
    @Query private var allHabits: [Habit]
    @State private var isPermissionDenied = false
    @State private var didPickColor = false
    
    /// 9:00 AM today, the default reminder time.
    private static var defaultReminderTime: Date {
        Calendar.app.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    }
    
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
            _selectedColor = State(initialValue: Ink.nearest(toHex: habit.colorHex).hex)
            _icon = State(initialValue: habit.icon)
            _isReminderEnabled = State(initialValue: habit.isReminderEnabled)
            _reminderTime = State(initialValue: habit.reminderTime ?? Self.defaultReminderTime)
            _timeOfDay = State(initialValue: habit.timeOfDay)
            _scheduleDays = State(initialValue: Set(habit.customFrequencyDays ?? []))
            _monthDay = State(initialValue: habit.monthlyDay ?? Calendar.app.component(.day, from: habit.startDate))
            _tags = State(initialValue: habit.tagList)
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
            _selectedColor = State(initialValue: Ink.sky.hex)
            _icon = State(initialValue: "checkmark.circle.fill")
            _isReminderEnabled = State(initialValue: false)
            _reminderTime = State(initialValue: Self.defaultReminderTime)
            _timeOfDay = State(initialValue: .anytime)
            _scheduleDays = State(initialValue: [])
            _monthDay = State(initialValue: Calendar.app.component(.day, from: Date()))
            _tags = State(initialValue: [])
        }
    }
    
    let colors = ["#007AFF", "#FF3B30", "#34C759", "#FF9500", "#5856D6", "#FF2D55", "#5AC8FA", "#AF52DE"]
//    let icons = ["checkmark.circle.fill", "heart.fill", "star.fill", "bolt.fill", "flame.fill", "drop.fill", "figure.run", "book.fill"]
//
    
    var body: some View {
        NavigationStack {
            Form {
                if habit == nil {
                    templatesSection
                }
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
                
                Section {
                    Picker("When", selection: $timeOfDay) {
                        ForEach(HabitTimeOfDay.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("When")
                } footer: {
                    Text("Which part of the day the habit shows in on the Habits tab.")
                }

                Section {
                    Picker("Frequency", selection: $selectedFrequency) {
                        ForEach(HabitFrequency.allCases, id: \.self) { frequency in
                            Text(frequency.displayName).tag(frequency)
                        }
                    }
                    switch selectedFrequency {
                    case .weekly, .custom:
                        weekdayPicker
                    case .monthly:
                        Picker("Day of the month", selection: $monthDay) {
                            ForEach(1...31, id: \.self) { day in
                                Text(day.formatted(.number)).tag(day)
                            }
                        }
                    case .daily:
                        EmptyView()
                    }
                } header: {
                    Text("Frequency")
                } footer: {
                    Text(frequencyFooter)
                }

                tagsSection
                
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
                
                Section {
                    Toggle("Remind me", isOn: $isReminderEnabled)
                    if isReminderEnabled {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                    }
                    if isPermissionDenied {
                        Button("Turn On Notifications in Settings") {
                            if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                } header: {
                    Text("Reminder")
                } footer: {
                    if isReminderEnabled {
                        Text("You won't be reminded on days you've already done it.")
                    }
                }
                .onChange(of: isReminderEnabled) { _, enabled in
                    guard enabled else { isPermissionDenied = false; return }
                    Task {
                        isPermissionDenied = !(await NotificationManager.shared.requestAuthorization())
                    }
                }
                
                Section("Appearance") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ink")
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 12) {
                            ForEach(Ink.allCases) { ink in
                                let isSelected = selectedColor == ink.hex
                                Button {
                                    selectedColor = ink.hex
                                } label: {
                                    Circle()
                                        .fill(ink.color)
                                        .frame(width: 32, height: 32)
                                        .overlay {
                                            if isSelected {
                                                Image(systemName: "checkmark")
                                                    .font(.footnote.weight(.bold))
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                        .padding(3)
                                        .overlay(Circle().strokeBorder(isSelected ? ink.color : .clear, lineWidth: 2))
                                }
                                .buttonStyle(PressScaleButtonStyle())
                                .accessibilityLabel(ink.name)
                                .accessibilityAddTraits(isSelected ? .isSelected : [])
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .sensoryFeedback(.selection, trigger: selectedColor)
                    
                    iconGrid
                }
            }
            .onAppear {
                // A new habit starts in a colour no other habit has
                guard habit == nil, !didPickColor else { return }
                didPickColor = true
                selectedColor = HabitColors.pick(avoiding: allHabits).hex
            }
            .navigationTitle(habit == nil ? "New Habit" : "Edit Habit")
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
    
    // MARK: Templates

    @State private var appliedTemplate: String?

    private var templatesSection: some View {
        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(StarterHabit.all) { template in
                        let isApplied = appliedTemplate == template.id
                        Button {
                            apply(template)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: template.icon)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 36, height: 36)
                                    .background(Ink.nearest(toHex: template.colorHex).color.gradient,
                                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                Text(template.name)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(2, reservesSpace: true)
                                    .multilineTextAlignment(.leading)
                                Text(template.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            .frame(width: 116, alignment: .leading)
                            .padding(10)
                            .background(Color.cardBackground(for: colorScheme),
                                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(isApplied ? Ink.nearest(toHex: template.colorHex).color : .clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(PressScaleButtonStyle())
                        .accessibilityLabel("\(template.name), \(template.detail)")
                        .accessibilityHint("Fills in the form")
                        .accessibilityAddTraits(isApplied ? .isSelected : [])
                    }
                }
                .padding(.vertical, 4)
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 0))
            .sensoryFeedback(.selection, trigger: appliedTemplate)
        } header: {
            Text("Start from a template")
        } footer: {
            Text("Tap one to fill in the form, then change anything you like.")
        }
    }

    private func apply(_ template: StarterHabit) {
        withAnimation(.snappy) {
            appliedTemplate = template.id
            name = template.name
            selectedCategory = template.category
            selectedFrequency = .daily
            selectedType = template.type
            targetValue = template.target
            unit = template.unit ?? ""
            selectedColor = HabitColors.pick(preferred: template.colorHex, avoiding: allHabits).hex
            icon = template.icon
            timeOfDay = template.timeOfDay
        }
    }

    // MARK: Icon grid

    private var iconGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Icon")
            let tint = Ink.nearest(toHex: selectedColor).color
            // An icon from an older version or a template that isn't in the list still shows first
            let extra = IconAssets.icons.contains { $0.icon == icon } ? [] : [HabitIcon(id: 0, name: "Current", icon: icon)]
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6), spacing: 10) {
                ForEach(extra + IconAssets.icons) { asset in
                    let isSelected = icon == asset.icon
                    Button {
                        icon = asset.icon
                    } label: {
                        Image(systemName: asset.icon)
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(isSelected ? Color.white : Color.primary.opacity(0.75))
                            .frame(width: 40, height: 40)
                            .background(isSelected ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(Color.secondary.opacity(0.1)),
                                        in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(PressScaleButtonStyle())
                    .accessibilityLabel(asset.name)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.selection, trigger: icon)
    }

    // MARK: - Schedule

    private var weekdayPicker: some View {
        HStack(spacing: 6) {
            ForEach(orderedWeekdays, id: \.self) { day in
                let on = scheduleDays.contains(day)
                Button {
                    if on { scheduleDays.remove(day) } else { scheduleDays.insert(day) }
                } label: {
                    Text(day.displayName.prefix(1))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(on ? Color.accent : Color.secondary.opacity(0.12), in: Circle())
                        .foregroundStyle(on ? Color.white : Color.primary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(day.displayName)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.selection, trigger: scheduleDays)
    }

    /// Weekdays, Monday first.
    private var orderedWeekdays: [WeekDay] {
        let first = Calendar.app.firstWeekday
        return (0..<7).compactMap { WeekDay(rawValue: (first - 1 + $0) % 7 + 1) }
    }

    private var frequencyFooter: String {
        switch selectedFrequency {
        case .daily:
            return "Shows every day."
        case .weekly, .custom:
            if scheduleDays.isEmpty { return "No days picked: it shows every day. Pick days to show it only then." }
            let names = orderedWeekdays.filter(scheduleDays.contains).map(\.displayName)
            return "Shows on " + ListFormatter.localizedString(byJoining: names) + "."
        case .monthly:
            return monthDay > 28
                ? "Shows on day \(monthDay) of each month, or the month's last day when it's shorter."
                : "Shows on day \(monthDay) of each month."
        }
    }

    private func applySchedule(to habit: Habit) {
        switch selectedFrequency {
        case .daily:
            habit.customFrequencyDays = nil
            habit.monthlyDay = nil
        case .weekly, .custom:
            habit.customFrequencyDays = scheduleDays.isEmpty ? nil : orderedWeekdays.filter(scheduleDays.contains)
            habit.monthlyDay = nil
        case .monthly:
            habit.customFrequencyDays = nil
            habit.monthlyDay = monthDay
        }
    }

    // MARK: - Tags (F-57)

    private var cleanTags: [String] { Habit.cleanTags(tags) }

    /// Tags used on other habits plus a few starters, minus the ones already on this habit.
    private var tagSuggestions: [String] {
        let used = Set(cleanTags.map { $0.lowercased() })
        let existing = Habit.cleanTags(allHabits.flatMap(\.tagList))
        let starters = ["Morning", "Work", "Health", "Home", "Fitness", "Learning"]
        return Habit.cleanTags(existing + starters).filter { !used.contains($0.lowercased()) }.prefix(10).map { $0 }
    }

    private var tagsSection: some View {
        Section {
            if !cleanTags.isEmpty {
                TagChipsRow(tags: cleanTags, removable: true) { tag in
                    tags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
                }
            }
            HStack {
                TextField("Add a tag", text: $newTag)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .onSubmit(addTypedTag)
                if !newTag.trimmingCharacters(in: .whitespaces).isEmpty {
                    Button("Add", action: addTypedTag)
                }
            }
            if !tagSuggestions.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(tagSuggestions, id: \.self) { tag in
                            Button {
                                tags.append(tag)
                            } label: {
                                Label(tag, systemImage: "plus")
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.secondary.opacity(0.12), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Add tag \(tag)")
                        }
                    }
                }
            }
        } header: {
            Text("Tags")
        } footer: {
            Text("Filter and group your habits by tag on the Habits tab.")
        }
    }

    private func addTypedTag() {
        let parts = newTag.split(separator: ",").map(String.init)
        tags.append(contentsOf: parts)
        newTag = ""
    }

    private func saveHabit() {
           if let existingHabit = habit {
               // Update existing habit
               existingHabit.name = name
               existingHabit.habitDescription = description.isEmpty ? nil : description
               existingHabit.category = selectedCategory
               existingHabit.frequency = selectedFrequency
               applySchedule(to: existingHabit)
               existingHabit.tags = cleanTags.isEmpty ? nil : cleanTags
               existingHabit.type = selectedType
               existingHabit.targetValue = targetValue
               existingHabit.unit = unit.isEmpty ? nil : unit
               existingHabit.colorHex = selectedColor
               existingHabit.icon = icon
               existingHabit.isReminderEnabled = isReminderEnabled
               existingHabit.reminderTime = isReminderEnabled ? reminderTime : nil
               existingHabit.timeOfDay = timeOfDay
               existingHabit.updatedAt = Date() // Update timestamp to trigger change detection
               
               // Explicitly save the context to ensure changes are persisted
               do {
                   try modelContext.save()
               } catch {
                   print("Error saving habit: \(error)")
               }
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
               newHabit.isReminderEnabled = isReminderEnabled
               newHabit.reminderTime = isReminderEnabled ? reminderTime : nil
               newHabit.timeOfDay = timeOfDay
               applySchedule(to: newHabit)
               newHabit.tags = cleanTags.isEmpty ? nil : cleanTags
               modelContext.insert(newHabit)
               try? modelContext.save()
               AppRouter.shared.justAddedHabitID = newHabit.id
           }
           Task {
               await NotificationManager.shared.refreshAll()
           }
           dismiss()
       }
}

 
#Preview {
    let selectedHabit = Habit(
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
