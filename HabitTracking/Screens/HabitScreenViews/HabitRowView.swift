//
//  HabitRowView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

struct HabitRowView: View {
    let habit: Habit
    let date: Date
    var isVisible: Bool = true
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Entrance for a newly added habit: ring draws in, the row glows in its ink, haptic.
    @State private var ringDrawIn: Double = 1
    @State private var isGlowing = false
    @State private var addedFeedback = 0
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var isRunning: Bool = false
    @State private var startDate: Date?
    @State private var lastSavedTime: Int? = nil // Add this to track the last saved value
    @State private var displayTime: Int? = nil // Add this to hold the display value

    private var isCompleted: Bool {
        HabitUtils.isCompleted(habit: habit, date: date)
    }
    
    private var isDuration: Bool {
        habit.type == .duration
    }

    /// Gets the completion record for the selected date
    private var completionForDate: HabitCompletion? {
        let calendar = Calendar.current
        return (habit.completions ?? []).first { completion in
            calendar.isDate(completion.date, inSameDayAs: date)
        }
    }

    private var totalElapsedSeconds: Int {
        guard isDuration else { return 0 }
        
        if isRunning {
            // While running: show live updating time
            let completedSeconds = (habit.completedTime ?? 0) * 60
            return completedSeconds + Int(elapsedTime)
        } else if let display = displayTime {
            // Just stopped: show the captured final value
            return display
        } else {
            // Normal state: show stored completed time
            return (habit.completedTime ?? 0) * 60
        }
    }
    
    /// Gets the current progress value for the habit on the selected date
    /// - For duration habits: returns total seconds
    /// - For other habits: uses the completion's value field
    private var currentProgressValue: Int {
        if isDuration {
            return totalElapsedSeconds
        } else {
            return completionForDate?.value ?? 0
        }
    }

    private var ink: Color { habit.swiftUIColor }

    var body: some View {
        Group {
            if isVisible {
                journalRow
            } else {
                compactRow
            }
        }
        .listRowBackground(isVisible
                           ? AnyView(journalRowBackground)
                           : AnyView(Color.cardBackground(for: colorScheme).overlay(ink.opacity(isGlowing ? 0.18 : 0))))
        .sensoryFeedback(.success, trigger: addedFeedback)
        .onAppear(perform: playEntranceIfNew)
        .id(habit.id) // so Home can scroll to a just-added habit
        .onChange(of: scenePhase) { _, newPhase in
            // Timers don't fire while suspended; catch up with the wall clock when visible again
            if newPhase == .active { syncElapsedTime() }
        }
        .onDisappear {
            // Clean up timer when view disappears
            stopTimer()
        }
    }

    // MARK: - New habit entrance

    /// Plays once, for the habit that was just created: the ring draws itself in the
    /// habit's color, the row glows briefly, then a success haptic. Waits for the
    /// Add sheet to finish closing so it isn't hidden behind it.
    private func playEntranceIfNew() {
        guard AppRouter.shared.justAddedHabitID == habit.id else { return }
        AppRouter.shared.justAddedHabitID = nil
        if !reduceMotion { ringDrawIn = 0 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            if reduceMotion {
                isGlowing = true
            } else {
                withAnimation(.easeOut(duration: 0.35)) { ringDrawIn = 1 }
                withAnimation(.easeOut(duration: 0.2)) { isGlowing = true }
            }
            try? await Task.sleep(for: .milliseconds(350))
            addedFeedback += 1
            withAnimation(.easeOut(duration: 0.6)) { isGlowing = false }
        }
    }

    // MARK: - Home ("day page") row

    /// Page color, with a faint wash of the habit's ink once it's done.
    private var journalRowBackground: some View {
        JournalPalette.page(colorScheme)
            .overlay(ink.opacity(isGlowing ? 0.18 : (isCompleted ? 0.08 : 0)))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: isCompleted)
    }

    /// Tick box to tap, the habit's name with its progress, and the last 7 days on the right.
    private var journalRow: some View {
        HStack(alignment: .center, spacing: 8) {
            HabitProgressButton(
                goal: goal,
                value: buttonValue,
                isComplete: isCompleted,
                isRunning: isRunning,
                tint: ink,
                size: 36,
                drawIn: ringDrawIn,
                onTap: primaryAction,
                onUndoOne: undoOneAction,
                onReset: resetDay
            )
            .padding(.leading, -6)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: habit.icon)
                        .font(.footnote)
                        .foregroundStyle(ink)
                        .frame(width: 16)
                    Text(habit.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(isCompleted ? .secondary : .primary)
                        .lineLimit(1)
                }
                detailLine
            }

            Spacer(minLength: 8)

            if isRunning {
                Text(timeString(from: elapsedTime))
                    .font(.subheadline.weight(.medium).monospacedDigit())
                    .foregroundStyle(ink)
            } else {
                HabitHeatmapView(habit: habit, endDate: date, cellSize: 8, spacing: 3)
            }
        }
        .frame(minHeight: 52)
        // Ruled-paper lines run the full width of every row, whatever the row contains
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }

    /// Tallies or a progress line, plus the streak, under the name.
    @ViewBuilder
    private var detailLine: some View {
        let showsProgress = habit.type != .boolean
        if showsProgress || showsStreak {
            HStack(spacing: 8) {
                if isDuration {
                    InkProgressLine(fraction: progressFraction, ink: ink)
                    progressText
                } else if showsProgress {
                    if habit.targetValue <= 12 {
                        TallyMarks(value: currentProgressValue, target: habit.targetValue, ink: ink)
                    } else {
                        InkProgressLine(fraction: progressFraction, ink: ink)
                    }
                    progressText
                }
                streakBadge
            }
            .padding(.leading, 22)
        }
    }

    private var progressFraction: Double {
        guard habit.type != .boolean, habit.targetValue > 0 else { return 0 }
        let target = Double(isDuration ? habit.targetValue * 60 : habit.targetValue)
        return Double(currentProgressValue) / target
    }

    private var goal: HabitGoal {
        switch habit.type {
        case .boolean: return .once
        case .duration: return .duration(TimeInterval(habit.targetValue * 60))
        default: return .count(habit.targetValue)
        }
    }

    /// What the button shows: 0/1, the count so far, or seconds so far.
    private var buttonValue: Double {
        habit.type == .boolean ? (isCompleted ? 1 : 0) : Double(currentProgressValue)
    }

    /// "Undo one" only makes sense for counted habits.
    private var undoOneAction: (() -> Void)? {
        habit.type == .boolean || isDuration ? nil : { undoOne() }
    }

    /// Long-press "Undo one" for counted habits.
    private func undoOne() {
        guard let completion = completionForDate, completion.value > 0 else { return }
        let wasCompleted = completion.status == .completed
        completion.value -= 1
        if completion.value == 0 {
            habit.completions?.removeAll { $0 === completion }
            if wasCompleted { habit.totalAttempts = max(0, habit.totalAttempts - 1) }
        } else {
            completion.status = .partial
        }
        if wasCompleted {
            habit.totalCompletions = max(0, habit.totalCompletions - 1)
            habit.updateStreak()
        }
        habit.updatedAt = Date()
        try? modelContext.save()
    }

    /// Long-press "Reset": clears this day's progress.
    private func resetDay() {
        stopTimer()
        elapsedTime = 0
        displayTime = nil
        let wasCompleted = completionForDate?.status == .completed
        let calendar = Calendar.current
        habit.completions?.removeAll { calendar.isDate($0.date, inSameDayAs: date) }
        if isDuration { habit.completedTime = 0 }
        if wasCompleted {
            habit.totalCompletions = max(0, habit.totalCompletions - 1)
            habit.totalAttempts = max(0, habit.totalAttempts - 1)
            habit.updateStreak()
        }
        habit.updatedAt = Date()
        try? modelContext.save()
    }

    /// Tap on the tick: toggle/count for regular habits, start/stop the timer for timed ones.
    private func primaryAction() {
        if isDuration {
            toggleTimer()
        } else {
            toggleCompletion()
        }
    }

    private func toggleTimer() {
        if isRunning {
            // Capture the final total before any updates
            let finalSeconds = totalElapsedSeconds
            stopTimer()

            // Convert elapsed seconds to minutes, rounding up
            let elapsedMinutes = (Int(elapsedTime) + 59) / 60
            habit.completedTime = (habit.completedTime ?? 0) + elapsedMinutes

            // Keep showing the final value until the stored one catches up
            displayTime = finalSeconds
            elapsedTime = 0

            if let completedMinutes = habit.completedTime,
               completedMinutes >= habit.targetValue && !isCompleted {
                toggleCompletion()
            }
            try? modelContext.save()
        } else {
            lastSavedTime = nil
            displayTime = nil
            startTimer()
        }
    }

    // MARK: - Habits tab row

    private var compactRow: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title3)
            }
            VStack(alignment: .leading, spacing: 8) {
                habitHeader(isVisible: false)
                HStack {
                    progressText
                    Spacer()
                    heatmap
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func toggleCompletion() {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!

        // For boolean habits, toggle completion on/off
        if habit.type == .boolean {
            if isCompleted {
                habit.completions?.removeAll { completion in
                    completion.date >= dayStart && completion.date < dayEnd
                }
                habit.totalCompletions = max(0, habit.totalCompletions - 1)
                habit.totalAttempts = max(0, habit.totalAttempts - 1)
                habit.updateStreak()
            } else {
                habit.completeToday(date: date)
            }
        } else if habit.type == .duration {
            // For duration habits, mark as completed when target time is reached
            if !isCompleted {
                habit.completeToday(date: date)
            }
        } else {
            // For quantifiable habits (glasses, steps, pages, etc.), increment by 1
            if let existingCompletion = completionForDate {
                // Increment existing completion value
                let newValue = existingCompletion.value + 1
                existingCompletion.value = newValue

                // Update status based on whether target is reached
                if newValue >= habit.targetValue {
                    existingCompletion.status = .completed
                    if existingCompletion.value - 1 < habit.targetValue {
                        // Just reached target, increment stats
                        habit.totalCompletions += 1
                        habit.lastCompletedDate = date
                        habit.updateStreak()
                        habit.announceCompleted(on: date)
                    }
                } else {
                    existingCompletion.status = .partial
                }
            } else {
                // Create new completion with value = 1
                habit.completeToday(value: 1, date: date)
            }
        }

        try? modelContext.save()
    }
    /// Formats seconds as minutes:seconds (e.g., 125 seconds -> "2:05")
    private func formatSecondsAsMinSec(_ seconds: Int) -> String {
        let min = seconds / 60
        let sec = seconds % 60
        return String(format: "%d:%02d", min, sec)
    }
    
    private func startTimer() {
        isRunning = true
        startDate = Date()
        elapsedTime = 0
        // Update timer every 1 second for better performance
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            syncElapsedTime()
        }
    }

    /// Recomputes elapsed time from the wall clock, so time spent suspended still counts.
    private func syncElapsedTime() {
        guard let startDate else { return }
        elapsedTime = Date().timeIntervalSince(startDate)
    }
    
    private func stopTimer() {
        syncElapsedTime()
        startDate = nil
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) / 60 % 60
        let seconds = Int(timeInterval) % 60
 
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private var progressText: some View {
        Group {
            if habit.type != .boolean, let unit = habit.unit {
                if isDuration {
                    // Duration habits: whole minutes done of the target
                    // (currentProgressValue is in seconds, targetValue in minutes)
                    Text("\(currentProgressValue / 60) of \(habit.targetValue) min")
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                } else {
                    // Non-duration habits (steps, pages, glasses, etc.): show value/target unit
                    Text("\(currentProgressValue) of \(habit.targetValue) \(unit)")
                        .font(.footnote.monospacedDigit())
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                }
            }
        }
    }
    
    private func habitHeader(isVisible: Bool = false) -> some View {
        Group{
        if isVisible {
            VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    if hasMetaLine {
                        HStack(spacing: 8) {
                            progressText
                            streakBadge
                        }
                    }
                }
            }
            else{
                HStack{
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    Spacer()
                    streakBadge
                }
            }
        }
    }

    /// Streaks show from 2 days up; a single day or zero isn't a streak yet.
    private var showsStreak: Bool { habit.currentStreak >= 2 }

    private var hasMetaLine: Bool {
        showsStreak || (habit.type != .boolean && habit.unit != nil)
    }

    /// Flame with the current streak, plus a snowflake when this week's streak freeze saved it.
    @ViewBuilder
    private var streakBadge: some View {
        if showsStreak {
            HStack(spacing: 4) {
                Image(systemName: "flame")
                Text("\(habit.currentStreak) days")
                    .monospacedDigit()
                if habit.usedStreakFreezeThisWeek {
                    Image(systemName: "snowflake")
                }
            }
            .font(.footnote)
            .foregroundColor(Color.textSecondary(for: colorScheme))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(habit.usedStreakFreezeThisWeek
                                ? "\(habit.currentStreak) day streak, protected by this week's streak freeze"
                            : "\(habit.currentStreak) day streak")
        }
    }

    private var heatmap: some View {
        HabitHeatmapView(habit: habit, endDate: date)
    }

}
 

 
#Preview("Light") {
    PreviewContent()
        .environment(\.colorScheme, .light)
}

#Preview("Dark") {
    PreviewContent()
        .environment(\.colorScheme, .dark)
}

private struct PreviewContent: View {
    let habit = Habit(
        name: "Family Dinner",
        habitDescription: "Family dinner without distractions",
        category: .social,
        frequency: .weekly,
        type: .boolean,
        targetValue: 1,
        unit: nil,
        colorHex: "#EF476F",
        icon: "fork.knife",
        startDate: Date().addingTimeInterval(-90 * 24 * 60 * 60)
    )

    let habit2 = Habit(
        name: "Podcast Recording",
        habitDescription: "Record weekly podcast episode",
        category: .mindfulness,
        frequency: .weekly,
        type: .periodic,
        targetValue: 90,
        unit: "minutes",
        colorHex: "#9B5DE5",
        icon: "mic",
        startDate: Date().addingTimeInterval(-120 * 24 * 60 * 60)
    )

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 32) {
            HabitRowView(habit: habit, date: .now, isVisible: true)
            HabitRowView(habit: habit2, date: .now, isVisible: false)
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .modelContainer(ModelContainer.previewContainer())
    }
}

