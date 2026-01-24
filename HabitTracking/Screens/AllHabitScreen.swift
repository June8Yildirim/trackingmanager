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
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showingAddHabit = false
    @State private var showingShareHabit = false
    private var today = Date()
    @State private var selectedHabit: Habit?
    @State private var habitToShare: Habit?
    
    @Query(sort: \Habit.name, order: .forward) private var habits: [Habit]
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        if isIPad {
            iPadLayout
        } else {
            iPhoneLayout
        }
    }
    
    private var iPhoneLayout: some View {
        NavigationView {
            List {
                Section {
                    ForEach(activeHabits) { habit in
                        HabitRowView(habit: habit, date: today,isVisible: false)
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
        }
    }
    
    private var iPadLayout: some View {
        NavigationStack {
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    // Left sidebar - Categories or filters
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Habits")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                            .padding(.top)
                        
                        Text("\(activeHabits.count) Active")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        Divider()
                        
                        // Quick stats
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Stats")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            let completedToday = activeHabits.filter { habit in
                                let dayStart = Calendar.current.startOfDay(for: today)
                                let dayEnd = Calendar.current.date(byAdding: .day, value: 1, to: dayStart)!
                                return (habit.completions ?? []).contains { completion in
                                    completion.status == .completed &&
                                    completion.date >= dayStart &&
                                    completion.date < dayEnd
                                }
                            }.count
                            
                            StatRow(title: "Completed Today", value: "\(completedToday)")
                            StatRow(title: "Total Habits", value: "\(activeHabits.count)")
                            
                            let totalStreak = activeHabits.reduce(0) { $0 + $1.currentStreak }
                            StatRow(title: "Total Streak", value: "\(totalStreak)")
                        }
                        .padding()
                        .background(Color.cardBackground(for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                        
                        Spacer()
                    }
                    .frame(width: min(280, geometry.size.width * 0.25))
                    .background(Color.backgroundSecondary(for: colorScheme))
                    
                    // Main content - Habits grid/list
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(activeHabits) { habit in
                                HabitCardView(habit: habit, date: today)
                                    .onTapGesture {
                                        selectedHabit = habit
                                    }
                            }
                        }
                        .padding()
                    }
                    .background(Color.backgroundPrimary(for: colorScheme))
                    .navigationTitle("All Habits")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showingAddHabit = true }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                            }
                            .tint(Color.accent(for: colorScheme))
                        }
                    }
                }
            }
            .sheet(item: $selectedHabit) { habitEdit in
                AddHabitView(habit: habitEdit)
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundColor(.accent)
        }
    }
}

struct HabitCardView: View {
    let habit: Habit
    let date: Date
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(habit.swiftUIColor.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: habit.icon)
                        .foregroundColor(habit.swiftUIColor)
                        .font(.title3)
                }
                
                Spacer()
                
                if HabitUtils.isCompleted(habit: habit, date: date) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title3)
                }
            }
            
            Text(habit.name)
                .font(.headline)
                .foregroundColor(Color.textPrimary(for: colorScheme))
                .lineLimit(2)
            
            HStack {
                Label("\(habit.currentStreak)", systemImage: "flame.fill")
                    .font(.caption)
                    .foregroundColor(.orange)
                
                Spacer()
                
                if let unit = habit.unit {
                    Text("\(habit.targetValue) \(unit)")
                        .font(.caption)
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                }
            }
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}


#Preview {
    AllHabitScreen()        .modelContainer(ModelContainer.previewContainer())

}
