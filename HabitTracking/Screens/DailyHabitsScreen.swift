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
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    // Animated so a habit glides from "To do" into "Completed" when it's checked off.
    @Query(sort: [SortDescriptor(\Habit.name, order: .forward),
                 SortDescriptor(\Habit.createdAt, order: .reverse)],
           animation: .snappy(duration: 0.3))
    private var habits: [Habit]
    @Query private var moods: [Mood]
    
    @State private var showingAddHabit = false
    @State private var showingSettings = false
    @State private var selectedDate = Date()
    private var router = AppRouter.shared
    
    private var today: Date { Date() }

    /// Short, interruptible change when moving between days; none with Reduce Motion.
    private var dayChangeAnimation: Animation? {
        reduceMotion ? nil : .snappy(duration: 0.25)
    }
    private let calendar = Calendar.current
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    /// Habits for the day's To do / Completed lists. Weekly habits live in "This week" instead,
    /// so they're never listed twice.
    private var habitsForSelectedDate: [Habit] {
        activeHabits.filter { habit in
            habit.frequency != .weekly && habit.isScheduledForDate(selectedDate)
        }
    }

    /// Weekly habits due this week, shown as cards in "This week".
    private var weekSectionHabits: [Habit] {
        activeHabits.filter { $0.frequency == .weekly && isScheduledThisWeek($0) }
    }
    
    private var completedHabitsForSelectedDate: [Habit] {
        habitsForSelectedDate.filter { habit in
            isCompletedForDate(habit, date: selectedDate)
        }
    }
    
    private var incompleteHabitsForSelectedDate: [Habit] {
        let incomplete = habitsForSelectedDate.filter { habit in
            !isCompletedForDate(habit, date: selectedDate)
        }
        // On a heavy (dusky or rainy) day, the habits you usually manage come first: an easy win to start
        guard isEasiestFirst else { return incomplete }
        // The last 30 days, missed days included (`completionRate` alone only sees days with a check-in)
        return incomplete
            .map { (habit: $0, rate: $0.completionRate(lastDays: 30) ?? 0) }
            .sorted { $0.rate > $1.rate }
            .map(\.habit)
    }

    private var isEasiestFirst: Bool {
        isSelectedDateToday && (moodForSelectedDate?.moodType.weather.isLow ?? false)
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
    
    /// Large title: the day being shown, e.g. "Friday, Dec 5".
    private var titleText: String {
        selectedDate.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    /// Small label between the arrows: "Today", "Yesterday" or "3 days ago". Tapping it returns to today.
    private var relativeDayText: String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: selectedDate),
                                           to: calendar.startOfDay(for: today)).day ?? 0
        switch days {
        case 0: return "Today"
        case 1: return "Yesterday"
        default: return "\(days) days ago"
        }
    }

    var body: some View {
        NavigationStack {
            if isIPad {
                iPadLayout
            } else {
                iPhoneLayout
            }
        }
        // Add Habit floats at the bottom-right, just above the tab bar
        .overlay(alignment: .bottomTrailing) {
            addHabitButton
                .padding(.trailing, 20)
                .padding(.bottom, 8)
        }
        .sensoryFeedback(.selection, trigger: calendar.startOfDay(for: selectedDate))
        #if DEBUG
        // Debug builds: `-openSettings YES` opens Settings at launch (for design checks)
        .task {
            if UserDefaults.standard.bool(forKey: "openSettings") { showingSettings = true }
        }
        #endif
    }

    private var settingsButton: some View {
        Button(action: { showingSettings = true }) {
            Image(systemName: "gearshape")
                .font(.title3)
        }
        .tint(.primary)
        .accessibilityLabel("Settings")
    }

    private var addHabitButton: some View {
        Button(action: { showingAddHabit = true }) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(Color.accent(for: colorScheme).gradient, in: Circle())
                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: Color.accent(for: colorScheme).opacity(0.4), radius: 12, y: 6)
                .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add habit")
    }

    private var moodForSelectedDate: Mood? {
        moods.first { calendar.isDate($0.moodDate, inSameDayAs: selectedDate) }
    }

    /// The journal heading at the top of the day page.
    private var dayCard: some View {
        DayCardView(
            date: selectedDate,
            habits: habitsForSelectedDate,
            completedIDs: Set(completedHabitsForSelectedDate.map(\.id)),
            mood: moodForSelectedDate,
            isToday: isSelectedDateToday,
            onMoodTap: { router.openMoodEntry() }
        )
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 4, bottom: 0, trailing: 4))
    }

    private var iPhoneLayout: some View {
        ScrollViewReader { proxy in
        List {
                Section {
                    dayCard
                }

                // Weekly habits section (if any)
                if hasWeeklyHabits {
                    Section {
                        WeeklyHabitsCarousel(habits: weekSectionHabits, today: selectedDate)
                    } header: {
                        Text("This week")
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
                        Text(isEasiestFirst ? "To do · easiest first" : "To do")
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
                let otherHabits = activeHabits.filter { !habitsForSelectedDate.contains($0) && !weekSectionHabits.contains($0) }
                if !otherHabits.isEmpty {
                    Section {
                        ForEach(otherHabits) { habit in
                            HabitRowView(habit: habit, date: selectedDate)
                        }
                        .onDelete(perform: deleteHabits)
                    } header: {
                        Text("Not scheduled today")
                    }
                }
            }
            .simultaneousGesture(daySwipeGesture)
            .transaction { if reduceMotion { $0.animation = nil } }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(JournalPalette.paper(colorScheme))
            
            .navigationTitle(titleText)
            .navigationBarTitleDisplayMode(.inline)
            .contentMargins(.top, 0, for: .scrollContent)
            .contentMargins(.bottom, 72, for: .scrollContent)
            .listSectionSpacing(20)
            .toolbar {
                ToolbarItemGroup(placement: .principal) {
                    HStack(spacing: 16) {
                        // Previous date button
                        Button(action: {
                            withAnimation(dayChangeAnimation) {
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
                            withAnimation(dayChangeAnimation) {
                                selectedDate = today
                            }
                        }) {
                            Text(relativeDayText)
                                .font(.headline)
                                .foregroundColor(.primary)
                                .contentTransition(.numericText())
                        }
                        
                        // Next date button
                        Button(action: {
                            withAnimation(dayChangeAnimation) {
                                selectedDate = calendar.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
                            }
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        .disabled(calendar.isDate(selectedDate, inSameDayAs: today) || selectedDate > today)
                    }
                    .accessibilityHint(isSelectedDateToday ? "" : "Tap the day to return to today")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    settingsButton
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsScreen()
            }
            .onChange(of: router.justAddedHabitID) { _, newID in
                scrollToNewHabit(newID, proxy: proxy)
            }
        }
    }
    
    private var iPadLayout: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // Left sidebar - Date navigation and stats
                VStack(spacing: 20) {
                    // Date picker
                    VStack(spacing: 12) {
                        Text(dateHeaderText)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 16) {
                            Button(action: {
                                withAnimation(dayChangeAnimation) {
                                    selectedDate = calendar.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
                                }
                            }) {
                                Image(systemName: "chevron.left")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .background(Color.cardBackground(for: colorScheme))
                                    .clipShape(Circle())
                            }
                            
                            Button(action: {
                                withAnimation(dayChangeAnimation) {
                                    selectedDate = today
                                }
                            }) {
                                Text("Today")
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color.accent(for: colorScheme))
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                            }
                            
                            Button(action: {
                                withAnimation(dayChangeAnimation) {
                                    selectedDate = calendar.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
                                }
                            }) {
                                Image(systemName: "chevron.right")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                    .frame(width: 44, height: 44)
                                    .background(Color.cardBackground(for: colorScheme))
                                    .clipShape(Circle())
                            }
                            .disabled(calendar.isDate(selectedDate, inSameDayAs: today) || selectedDate > today)
                        }
                    }
                    .padding()
                    .background(Color.cardBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Today's Progress")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Total Habits")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(habitsForSelectedDate.count)")
                                    .font(.headline)
                                    .foregroundColor(.accent)
                            }
                            
                            HStack {
                                Text("Completed")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(completedHabitsForSelectedDate.count)")
                                    .font(.headline)
                                    .foregroundColor(Ink.fern.color)
                            }
                            
                            HStack {
                                Text("Remaining")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(incompleteHabitsForSelectedDate.count)")
                                    .font(.headline)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    .padding()
                    .background(Color.cardBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Spacer()
                }
                .frame(width: min(300, geometry.size.width * 0.3))
                .padding()
                .background(Color.backgroundSecondary(for: colorScheme))
                
                // Main content - Habits list
                List {
                    // Weekly habits section (if any)
                    if hasWeeklyHabits {
                        Section {
                            WeeklyHabitsCarousel(habits: weekSectionHabits, today: selectedDate)
                        } header: {
                            Text("This week")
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
                            Text(isEasiestFirst ? "To do · easiest first" : "To do")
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
                    let otherHabits = activeHabits.filter { !habitsForSelectedDate.contains($0) && !weekSectionHabits.contains($0) }
                    if !otherHabits.isEmpty {
                        Section {
                            ForEach(otherHabits) { habit in
                                HabitRowView(habit: habit, date: selectedDate)
                            }
                            .onDelete(perform: deleteHabits)
                        } header: {
                            Text("Not scheduled today")
                        }
                    }
                }
                .simultaneousGesture(daySwipeGesture)
                .transaction { if reduceMotion { $0.animation = nil } }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .contentMargins(.bottom, 72, for: .scrollContent)
                .background(JournalPalette.paper(colorScheme))
                .frame(maxWidth: .infinity)
                .navigationTitle(titleText)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        settingsButton
                    }
                }
            }
            .background(JournalPalette.paper(colorScheme))
        }
        .background(JournalPalette.paper(colorScheme))
        .sheet(isPresented: $showingAddHabit) {
            AddHabitView()
        }
        .sheet(isPresented: $showingSettings) {
            SettingsScreen()
        }
    }
    
    // MARK: - New habit

    /// Brings a just-added habit into view (after the Add sheet closes) so its row can play its entrance.
    private func scrollToNewHabit(_ id: UUID?, proxy: ScrollViewProxy) {
        guard let id else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            withAnimation(reduceMotion ? nil : .snappy(duration: 0.35)) {
                proxy.scrollTo(id, anchor: .center)
            }
        }
    }

    // MARK: - Day swipe navigation

    /// Swipe right → previous day, swipe left → next day (never past today).
    private var daySwipeGesture: some Gesture {
        DragGesture(minimumDistance: 40)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                // Only react to clearly horizontal swipes so vertical scrolling is unaffected
                guard abs(dx) > 80, abs(dx) > abs(dy) * 2 else { return }
                changeDay(by: dx < 0 ? 1 : -1)
            }
    }

    private func changeDay(by days: Int) {
        guard let newDate = calendar.date(byAdding: .day, value: days, to: selectedDate) else { return }
        // Don't allow navigating into the future
        if days > 0 && calendar.startOfDay(for: newDate) > calendar.startOfDay(for: today) { return }
        withAnimation(dayChangeAnimation) {
            selectedDate = newDate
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
