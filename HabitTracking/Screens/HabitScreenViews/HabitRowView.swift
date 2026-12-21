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
    @State private var showingNote = false

    private var isSkipped: Bool { HabitActions.isSkipped(habit, on: date) }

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
            let completedSeconds = loggedMinutes * 60
            return completedSeconds + Int(elapsedTime)
        } else if let display = displayTime {
            // Just stopped: show the captured final value
            return display
        } else {
            // Normal state: show the minutes logged on this day
            return loggedMinutes * 60
        }
    }

    /// Minutes logged on the selected day (per day, never carried over from earlier days).
    private var loggedMinutes: Int {
        HabitActions.progress(habit, on: date).value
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
                onReset: resetDay,
                onNote: { showingNote = true },
                onSkip: toggleSkip,
                isSkipped: isSkipped
            )
            .padding(.leading, -6)
            .sheet(isPresented: $showingNote) { CheckInNoteSheet(habit: habit, date: date) }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: habit.icon)
                        .font(.footnote)
                        .foregroundStyle(ink)
                        .frame(width: 16)
                    Text(habit.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(isCompleted || isSkipped ? .secondary : .primary)
                        .lineLimit(1)
                    if HabitActions.completion(for: habit, on: date)?.hasContext == true {
                        Image(systemName: "note.text")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Has a note")
                    }
                }
                if isSkipped {
                    Text("Skipped")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                } else {
                    detailLine
                }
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
            // Whatever fits on one line: everything, then without the bar, then without the streak
            ViewThatFits(in: .horizontal) {
                detailRow(bar: true, streak: true)
                detailRow(bar: false, streak: true)
                detailRow(bar: false, streak: false)
            }
            .padding(.leading, 22)
        }
    }

    private func detailRow(bar: Bool, streak: Bool) -> some View {
        HStack(spacing: 8) {
            if habit.type != .boolean {
                if bar {
                    if !isDuration && habit.targetValue <= 12 {
                        TallyMarks(value: currentProgressValue, target: habit.targetValue, ink: ink)
                    } else {
                        InkProgressLine(fraction: progressFraction, ink: ink)
                    }
                }
                progressText
            }
            if streak { streakBadge }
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
        guard HabitActions.progress(habit, on: date).value > 0 else { return }
        HabitActions.increment(habit, by: -1, on: date)
        try? modelContext.save()
    }

    /// Long-press "Skip This Day" / "Undo Skip" (F-02).
    private func toggleSkip() {
        HabitActions.setSkipped(habit, !isSkipped, on: date)
        try? modelContext.save()
        Task { await NotificationManager.shared.refreshAll() }
    }

    /// Long-press "Reset": clears this day's progress (a note or mood on the day is kept).
    private func resetDay() {
        stopTimer()
        elapsedTime = 0
        displayTime = nil
        HabitActions.setValue(habit, to: 0, on: date)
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

            // Convert elapsed seconds to minutes, rounding up, and add them to this day
            let elapsedMinutes = (Int(elapsedTime) + 59) / 60

            // Keep showing the final value until the stored one catches up
            displayTime = finalSeconds
            elapsedTime = 0

            HabitActions.addFocusMinutes(elapsedMinutes, to: habit, on: date)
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
        switch habit.type {
        case .boolean:
            HabitActions.toggleDone(habit, on: date)
        case .duration:
            // Mark the timed habit done for the day (fills in the target minutes)
            if !isCompleted { HabitActions.markDone(habit, on: date) }
        default:
            // Counted habits (glasses, pages…): one more per tap
            HabitActions.increment(habit, by: 1, on: date)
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
                // Before the goal: "5 of 20 min". Once it's met the check says so: just "132 min".
                // (Duration: currentProgressValue is in seconds, targetValue in minutes.)
                let done = isDuration ? currentProgressValue / 60 : currentProgressValue
                let unitText = isDuration ? "min" : unit
                Text(done >= habit.targetValue ? "\(done) \(unitText)" : "\(done) of \(habit.targetValue) \(unitText)")
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .lineLimit(1)
                    .fixedSize()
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
                    .lineLimit(1)
                if habit.usedStreakFreezeThisWeek {
                    Image(systemName: "snowflake")
                }
            }
            .font(.footnote)
            .foregroundColor(Color.textSecondary(for: colorScheme))
            // Never split "2 days" over two lines
            .fixedSize()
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

