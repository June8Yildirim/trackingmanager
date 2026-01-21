//
//  HabitDetailView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//

import SwiftUI
import SwiftData

struct AllHabitScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @State private var showingAddHabit = false
    @State private var showingShareHabit = false
    private var today = Date()
    @State private var selectedHabit: Habit?
    @State private var habitToShare: Habit?
    
    @Query(sort: \Habit.name, order: .forward) private var habits: [Habit]
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    var body: some View {
        NavigationView{
            List{
                Section {
                    ForEach(activeHabits) { habit in
                        HabitRowView(habit: habit, date: today)
                        // Swipe actions are added to the row content
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                
                                // 1. Delete Button
                                Button(role: .destructive) {
                                    modelContext.delete(habit) // This removes it from 'habits', updating 'activeHabits'
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }.tint(Color.orange)
                                
                                // 2. Share Button
                                if !habit.isShared {
                                    Button {
                                        habitToShare = habit
                                        showingShareHabit = true
                                    } label: {
                                        Label("Share", systemImage: "person.2.fill")
                                    }
                                    .tint(.blue)
                                }
                                
                                // 3. Edit Button
                                Button {
                                    // Correct way to pass the habit and trigger the sheet
                                    selectedHabit = habit
//                                    showingAddHabit = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(Color.teal)
                            }
                    }
                }
            }            
            .listRowSpacing(15) // Adds 12pt of space between every row
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.backgroundPrimary(for: colorScheme)          )
            .navigationTitle("All Habits")
 
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddHabit = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(item: $selectedHabit) { habitEdit in
                AddHabitView(habit: habitEdit)
            }
            .sheet(item: $habitToShare) { habit in
                ShareHabitView(habit: habit)
            }
        }}
}

#Preview {
    AllHabitScreen()        .modelContainer(ModelContainer.previewContainer())

}
