//
//  HabitListView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct DailyHabitsScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Query(sort: [SortDescriptor(\Habit.name, order: .forward),
                 SortDescriptor(\Habit.createdAt, order: .reverse)])
    private var habits: [Habit]
    
    @State private var showingAddHabit = false
    @State private var showPomodoroScreen = false
    @State private var selectedDate = Date()
    
    private var today: Date { Date() }
    private let calendar = Calendar.current
    
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    private var habitsForSelectedDate: [Habit] {
        activeHabits.filter { habit in
            if habit.frequency == .weekly {
                // For weekly habits, show if scheduled for any day this week
                return isScheduledThisWeek(habit)
            } else {
                return habit.isScheduledForDate(selectedDate)
            }
        }
    }
    
    private var completedHabitsForSelectedDate: [Habit] {
        habitsForSelectedDate.filter { habit in
            isCompletedForDate(habit, date: selectedDate)
        }
    }
    
    private var incompleteHabitsForSelectedDate: [Habit] {
        habitsForSelectedDate.filter { habit in
            !isCompletedForDate(habit, date: selectedDate)
        }
    }
    
    private var isSelectedDateToday: Bool {
        calendar.isDate(selectedDate, inSameDayAs: today)
    }
    
    private var dateHeaderText: String {
        if isSelectedDateToday {
            return "Today"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: selectedDate)
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                // Weekly habits section (if any)
                if hasWeeklyHabits {
                    Section {
                        ForEach(activeHabits.filter { $0.frequency == .weekly && isScheduledThisWeek($0) }) { habit in
                            WeeklyHabitRowView(habit: habit, today: selectedDate)
                        }
                    } header: {
                        Text("This Week")
                    }
                }
                
                // Incomplete habits for selected date
                if !incompleteHabitsForSelectedDate.isEmpty {
                    Section {
                        ForEach(incompleteHabitsForSelectedDate) { habit in
                            HabitRowView(habit: habit, date: selectedDate)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text(dateHeaderText)
                    }
                }
                
                // Completed habits for selected date
                if !completedHabitsForSelectedDate.isEmpty {
                    Section {
                        ForEach(completedHabitsForSelectedDate) { habit in
                            HabitRowView(habit: habit, date: selectedDate)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text("Completed")
                    }
                }
                
                // Other active habits
                let otherHabits = activeHabits.filter { !habitsForSelectedDate.contains($0) }
                if !otherHabits.isEmpty {
                    Section {
                        ForEach(otherHabits) { habit in
                            HabitRowView(habit: habit, date: selectedDate)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text("Other Habits")
                    }
                }
            }
            .listRowSpacing(15) // Adds 12pt of space between every row
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.backgroundPrimary(for: colorScheme)          )
            
            .navigationTitle("My Habits")
            .toolbar {
                ToolbarItemGroup(placement: .principal) {
                    HStack(spacing: 16) {
                        // Previous date button
                        Button(action: {
                            withAnimation {
                                selectedDate = calendar.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
                            }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        
                        // Date display
                        Button(action: {
                            // Reset to today on tap
                            withAnimation {
                                selectedDate = today
                            }
                        }) {
                            VStack(spacing: 2) {
                                Text(dateHeaderText)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                if !isSelectedDateToday {
                                    Text("Tap to return to today")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        
                        // Next date button
                        Button(action: {
                            withAnimation {
                                selectedDate = calendar.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
                            }
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        .disabled(calendar.isDate(selectedDate, inSameDayAs: today) || selectedDate > today)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddHabit = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .tint(Color.accent(for: colorScheme))
                    
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showPomodoroScreen = true }) {
                        Image(systemName: "hourglass.circle")
                            .font(.title2)
                    }
                    .tint(Color.accent(for: colorScheme))

                }
            }
            .fullScreenCover(isPresented: $showPomodoroScreen){
                PomodoroScreen()
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
        }
    }
    
    private func isScheduledThisWeek(_ habit: Habit) -> Bool {
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: selectedDate)?.start ?? selectedDate
        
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
    
    private func isCompletedForDate(_ habit: Habit, date: Date) -> Bool {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return (habit.completions ?? []).contains { completion in
            completion.status == .completed &&
            completion.date >= dayStart &&
            completion.date < dayEnd
        }
    }
    
    private func deleteHabits(offsets: IndexSet) {
        withAnimation {
            var allHabits = incompleteHabitsForSelectedDate + completedHabitsForSelectedDate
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


// MARK: - Habit Heatmap View
#Preview {
    DailyHabitsScreen()
        .modelContainer(ModelContainer.previewContainer())
}
