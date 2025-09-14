import SwiftData
import SwiftUI

// MARK: - Main List View

struct HabitListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(TimerViewModel.self) private var timer

    @Query private var habits: [Habit]
    @Query private var userProfile: [UserProfile]

    @State private var showingAddHabit = false
    @State private var showingFilters = false
    @State private var searchText = ""
    @State private var selectedCategory: HabitCategory?
    @State private var selectedFrequency: HabitFrequency?
    @State private var sortOption: HabitSortOption = .name
    @State private var sortAscending = true
    @State private var showingCompletedOnly = false
    // Timer for updating all active timers
    private let globalTimer = Timer.publish(every: 1, on: .main, in: .common)
        .autoconnect()

    private var filteredHabits: [Habit] {
        var filtered = habits

        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { habit in
                habit.name.localizedCaseInsensitiveContains(searchText)
                    || (habit.habitDescription?
                        .localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }

        // Apply category filter
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        // Apply frequency filter
        if let frequency = selectedFrequency {
            filtered = filtered.filter { $0.frequency == frequency }
        }

        // Apply completion filter
        if showingCompletedOnly {
            filtered = filtered.filter { $0.isCompletedToday }
        }

        // Apply sorting
        filtered.sort(using: sortOption.sortDescriptor())

        return filtered
    }

    private var todaysHabits: [Habit] {
        habits.filter { habit in
            isHabitDueToday(habit)
        }
    }

    private var nonActiveHabits: [Habit] {
        filteredHabits.filter { habit in
            habit.status == .disactive && isHabitDueToday(habit)
        }
    }
    private var activeHabits: [Habit] {
        filteredHabits.filter { habit in
            habit.status == .active && isHabitDueToday(habit)
        }
    }
    private var completedHabits: [Habit] {
        filteredHabits.filter { habit in
            habit.status == .completed && isHabitDueToday(habit)
        }
    }
    private var skippedHabits: [Habit] {
        filteredHabits.filter { habit in
            habit.status == .paused && isHabitDueToday(habit)  // TODO: Combine all status and make it one
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Today's Progress Header
                if !todaysHabits.isEmpty {
                    TodaysProgressView(habits: todaysHabits)
                        .padding()
                        .background(Color(.systemGroupedBackground))
                }

                // Main List
                List {
                    if filteredHabits.isEmpty {
                        EmptyStateView(hasHabits: !habits.isEmpty)
                    } else {

                        Text("Not Started")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        ForEach(nonActiveHabits) { habit in
                            HabitRowView(habit: habit)
                                .swipeActions(edge: .trailing) {

                                    Button(
                                        "Edit",
                                        systemImage: "pencil"
                                    ) {
                                        // Handle edit action
                                        pausedHabit(habit)
                                    }
                                    .tint(.blue)
                                }
                                .swipeActions(edge: .leading) {
                                    if !habit.isStartedToday {
                                        Button(
                                            "Activate",
                                            systemImage:
                                                "restart.circle"
                                        ) {
                                            activateHabit(habit)
                                            timer.startTimer(for: habit.id)
                                        }
                                        .tint(.green)
                                    }
                                }
                        }

                        Text("Started")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        ForEach(activeHabits) { habit in
                            HabitRowView(habit: habit)
                                .swipeActions(edge: .trailing) {

                                    Button("Edit", systemImage: "pencil") {
                                        // Handle edit action
                                        pausedHabit(habit)
                                    }
                                    .tint(.blue)
                                }
                                .swipeActions(edge: .leading) {
                                    //TODO: start time counting
                                    if habit.isStartedToday {
                                        Button(
                                            "Complete",
                                            systemImage: "checkmark.circle"
                                        ) {
                                            completeHabit(habit)
                                            timer.stopTimer(for: habit.id)

                                        }
                                        .tint(.green)
                                    }
                                }
                        }

                        Text("Completed")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        ForEach(completedHabits) { habit in
                            HabitRowView(habit: habit)
                                .swipeActions(edge: .trailing) {

                                    Button("Edit", systemImage: "pencil") {
                                        // Redo same habit
                                        pausedHabit(habit)

                                    }
                                    .tint(.blue)
                                }
                                .swipeActions(edge: .leading) {
                                    if habit.isCompletedToday {
                                        Button(
                                            "Complete",
                                            systemImage: "checkmark.circle"
                                        ) {
                                            completeHabit(habit)
                                        }
                                        .tint(.green)
                                    }
                                }
                        }
                        Text("Skipped")
                            .font(.headline)
                            .foregroundColor(.secondary)

                        ForEach(skippedHabits) { habit in
                            HabitRowView(habit: habit)
                                .swipeActions(edge: .trailing) {

                                    Button("Edit", systemImage: "pencil") {
                                        // Restart habit
                                        timer.startTimer(for: habit.id)
                                    }
                                    .tint(.blue)
                                }
                                .swipeActions(edge: .leading) {
                                    if habit.isCompletedToday {
                                        Button(
                                            "Complete",
                                            systemImage: "checkmark.circle"
                                        ) {
                                            completeHabit(habit)
                                            timer.stopTimer(for: habit.id)
                                        }
                                        .tint(.green)
                                    }
                                }

                        }
                    }
                }

                .searchable(text: $searchText, prompt: "Search habits...")
                .refreshable {
                    // Refresh logic here
                }
            }
            .navigationTitle("My Habits")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Picker("Sort by", selection: $sortOption) {
                            ForEach(HabitSortOption.allCases, id: \.self) {
                                option in
                                Label(
                                    option.displayName,
                                    systemImage: "arrow.up.arrow.down"
                                )
                                .tag(option)
                            }
                        }

                        Button(action: { sortAscending.toggle() }) {
                            Label(
                                sortAscending
                                    ? "Sort Descending" : "Sort Ascending",
                                systemImage: sortAscending
                                    ? "arrow.down" : "arrow.up"
                            )
                        }

                        Divider()

                        Button(action: { showingFilters = true }) {
                            Label(
                                "Filters",
                                systemImage: "line.3.horizontal.decrease.circle"
                            )
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddHabit = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .onReceive(globalTimer) { _ in
                // Update all active timers
                for habitId in timer.activeTimers.keys {
                    timer.updateTime(for: habitId)
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
            .sheet(isPresented: $showingFilters) {
                HabitFiltersView(
                    selectedCategory: $selectedCategory,
                    selectedFrequency: $selectedFrequency,
                    showingCompletedOnly: $showingCompletedOnly
                )
            }

        }
    }

    private func completeHabit(_ habit: Habit) {
        let completion = HabitCompletion(
            habit: habit,
            date: Date(),
            value: habit.targetValue,
            status: .completed
        )

        modelContext.insert(completion)
        habit.status = .completed
        habit.totalCompletions += 1
        habit.totalAttempts += 1
        habit.updateStreak()

        try? modelContext.save()
    }

    private func pausedHabit(_ habit: Habit) {
        let completion = HabitSkipping(
            habit: habit,
            date: Date(),
            value: habit.targetValue,
            status: .skipped
        )

        modelContext.insert(completion)
        habit.status = .paused
        habit.totalAttempts += 1

        try? modelContext.save()
    }

    private func activateHabit(_ habit: Habit) {
        let activation = HabitActivation(
            habit: habit,
            date: Date(),
            value: habit.targetValue,
            status: .activated
        )
        habit.status = .active
        modelContext.insert(activation)
        habit.totalAttempts += 1

        try? modelContext.save()

    }

    private func isHabitDueToday(_ habit: Habit) -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let dayOfMonth = calendar.component(.day, from: today)

        switch habit.frequency {
        case .daily:
            return true
        case .weekly:
            return habit.customFrequencyDays?.contains(
                WeekDay(rawValue: weekday) ?? .sunday
            ) ?? true
        case .monthly:
            return habit.monthlyDay == dayOfMonth
        case .custom:
            return true  // Handle custom logic
        }
    }
}

//extension HabitDetailView.TimeFrame: CaseIterable {}

// MARK: - Preview Support

#Preview("Habit List") {
    let container = ModelContainer.habitTrackerContainer

    return HabitListView()
        .modelContainer(container)
        .environment(TimerViewModel())
}
