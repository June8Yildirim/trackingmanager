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
            .background(Color.backgroundTertiary(for: colorScheme)          )
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddHabit = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .tint(Color.backgroundPrimary(for: colorScheme))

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
        
        return (habit.completions ?? []).contains { completion in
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


// MARK: - Habit Heatmap View
#Preview {
    DailyHabitsScreen()
        .modelContainer(ModelContainer.previewContainer())
}
