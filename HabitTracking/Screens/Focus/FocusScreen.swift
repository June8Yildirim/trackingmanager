//
//  FocusScreen.swift
//  HabitTracking
//
//  The Focus tab: a dial timer with Pomodoro cycles, presets, habit logging, today's totals,
//  and links to stats and settings. The timer itself is `FocusSession`.
//

import SwiftUI
import SwiftData

struct FocusScreen: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Habit.name) private var habits: [Habit]

    @Bindable private var settings = FocusSettings.shared
    private let session = FocusSession.shared
    private let history = FocusHistory.shared

    @State private var now = Date()
    @State private var ticker: Timer?
    @State private var isVisible = false
    @State private var showTimeEntry = false
    @State private var showSettings = false

    private let presetMinutes = [5, 15, 25, 45, 60]

    private var palette: FocusDialPalette { FocusDialPalette(scheme: colorScheme) }

    /// Habits that track time, which focus minutes can be added to.
    private var timedHabits: [Habit] {
        habits.filter { $0.status == .active && $0.type == .duration }
    }

    private var focusHabit: Habit? {
        timedHabits.first { $0.id == session.focusHabitID }
    }

    private var dialTint: Color {
        session.phase.isBreak ? palette.breakTint : (focusHabit?.swiftUIColor ?? palette.accent)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if session.phase.isBreak {
                    breakContent
                } else {
                    focusContent
                }
            }
            .background { background }
            .animation(.easeInOut(duration: 0.5), value: session.phase.isBreak)
            .navigationTitle(session.phase.isBreak ? "" : "Focus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            // Breaks are always the dark "drift" screen
            .toolbarColorScheme(session.phase.isBreak ? .dark : nil, for: .navigationBar)
            .tint(session.phase.isBreak ? FocusBreakView.lavender : nil)
        }
        .environment(\.colorScheme, session.phase.isBreak ? .dark : colorScheme)
        .sensoryFeedback(.success, trigger: session.finishCount)
        .sheet(isPresented: $showSettings) {
            SettingsScreen(startAt: .focus)
        }
        .sheet(isPresented: noteSheetBinding) {
            if let id = session.pendingNoteRecordID {
                FocusNoteSheet(recordID: id)
                    .presentationDetents([.medium])
            }
        }
        .onAppear {
            isVisible = true
            startTicker()
            session.completeIfDue()
            session.syncAmbient()
            updateIdleTimer()
        }
        .onDisappear {
            isVisible = false
            stopTicker()
            updateIdleTimer()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Timers don't fire while suspended; catch up with the wall clock when visible again
            if newPhase == .active { tick() }
        }
        .onChange(of: session.isRunning) { updateIdleTimer() }
        .onChange(of: settings.keepAwake) { updateIdleTimer() }
    }

    // MARK: Break

    private var breakContent: some View {
        FocusBreakView(
            remaining: session.remaining(at: now),
            phase: session.phase,
            round: session.round,
            rounds: session.rounds,
            cyclesEnabled: settings.cyclesEnabled,
            isRunning: session.isRunning,
            endDate: session.endDate,
            onAddTime: { session.addTime(120); now = Date() },
            onStartNextRound: { session.startNextRound(); now = Date() },
            onStartBreak: { session.start(); now = Date() }
        )
        .frame(maxWidth: .infinity)
        .transition(.opacity)
    }

    @ViewBuilder
    private var background: some View {
        if session.phase.isBreak {
            ZStack {
                Color(white: 0.04)
                RadialGradient(colors: [FocusBreakView.lavender.opacity(0.14), .clear],
                               center: .init(x: 0.5, y: 0.35), startRadius: 20, endRadius: 420)
            }
            .ignoresSafeArea()
        } else {
            Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
        }
    }

    // MARK: Focus

    private var focusContent: some View {
                VStack(spacing: 20) {
                    modePicker
                    habitMenu
                    phaseHeader
                    FocusDialView(
                        seconds: session.remaining(at: now),
                        progress: session.isMidSession ? session.remainingFraction(at: now) : nil,
                        isRunning: session.isRunning,
                        isAdjustable: session.phase == .focus,
                        tint: dialTint,
                        onBeginAdjusting: { if session.isRunning { session.pause() } },
                        onSet: { session.setDuration($0) },
                        onPlayPause: playPause,
                        onTapReadout: {
                            if !session.isRunning, session.phase == .focus { showTimeEntry = true }
                        }
                    )
                    .frame(maxWidth: 440)
                    .padding(.horizontal)
                    .sheet(isPresented: $showTimeEntry) {
                        TimeEntrySheet(seconds: session.remaining()) { session.setDuration($0) }
                            .presentationDetents([.height(320)])
                    }
                    phaseControls
                    todaySummary
                }
                .padding(.vertical)
                .frame(maxWidth: .infinity)
                .transition(.opacity)
    }

    // MARK: Sections

    private var modePicker: some View {
        Picker("Mode", selection: $settings.cyclesEnabled) {
            Text("Timer").tag(false)
            Text("Pomodoro").tag(true)
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 280)
        .disabled(session.isMidSession)
        .onChange(of: settings.cyclesEnabled) { session.cyclesSettingChanged() }
    }

    @ViewBuilder
    private var habitMenu: some View {
        VStack(spacing: 8) {
            // Always shown, so there's one clear place to pick the habit.
            Menu {
                Button {
                    session.focusHabitID = nil
                } label: {
                    Label("Just a timer", systemImage: session.focusHabitID == nil ? "checkmark" : "timer")
                }
                Section("Count minutes toward") {
                    if timedHabits.isEmpty {
                        Text("No timed habits yet. Give a habit a time goal to see it here.")
                    }
                    ForEach(timedHabits) { habit in
                        Button {
                            session.focusHabitID = habit.id
                        } label: {
                            Label(habit.name, systemImage: session.focusHabitID == habit.id ? "checkmark" : habit.icon)
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: focusHabit?.icon ?? "timer")
                    Text(focusHabit.map { "Focus on \($0.name)" } ?? "Just a timer")
                        .lineLimit(1)
                    // A lock while a session runs: the habit belongs to the session
                    Image(systemName: session.isMidSession ? "lock.fill" : "chevron.up.chevron.down")
                        .font(.caption)
                }
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(minHeight: 44)
                .background(palette.chip, in: Capsule())
                .foregroundStyle(focusHabit?.swiftUIColor ?? palette.accent)
                .contentShape(Capsule())
            }
            .menuOrder(.fixed)
            .disabled(session.isMidSession)
            .opacity(session.isMidSession ? 0.7 : 1)
            .accessibilityLabel("Habit")
            .accessibilityValue(focusHabit?.name ?? "Just a timer")
            .accessibilityHint(session.isMidSession ? "Locked while a session is running. Reset to change it." : "Choose a habit to count focus minutes toward")
            if let message = session.lastLogMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .transition(.opacity)
            }
        }
    }

    private var phaseHeader: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: session.phase.icon)
                Text(phaseTitle)
                if session.isPaused {
                    Text("· Paused").foregroundStyle(.secondary)
                }
            }
            .font(.headline)
            .foregroundStyle(session.phase.isBreak ? palette.breakTint : .primary)

            if settings.cyclesEnabled {
                HStack(spacing: 8) {
                    ForEach(1...session.rounds, id: \.self) { i in
                        let done = i < session.round || (i == session.round && session.phase.isBreak)
                        Circle()
                            .fill(done ? dialTint : .clear)
                            .overlay(Circle().stroke(i == session.round ? dialTint : Color.secondary.opacity(0.5), lineWidth: 1.5))
                            .frame(width: 9, height: 9)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Round \(session.round) of \(session.rounds)")
            }
        }
    }

    private var phaseTitle: String {
        guard session.phase == .focus else { return session.phase.title }
        return settings.cyclesEnabled ? "Focus · Round \(session.round) of \(session.rounds)" : "Focus"
    }

    @ViewBuilder
    private var phaseControls: some View {
        if session.phase.isBreak {
            Button("Skip break", systemImage: "forward.end.fill") { session.skipBreak() }
                .buttonStyle(.bordered)
                .tint(palette.breakTint)
        } else if session.isMidSession {
            Button("Finish now", systemImage: "checkmark.circle") { session.endEarly() }
                .buttonStyle(.bordered)
                .tint(dialTint)
                .accessibilityHint("Ends the session and logs the minutes done so far")
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(presetMinutes, id: \.self) { m in
                        let selected = session.plannedSeconds == m * 60
                        Button {
                            session.setDuration(m * 60)
                        } label: {
                            Text("\(m) min")
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(selected ? dialTint.opacity(0.2) : palette.chip, in: Capsule())
                                .overlay(Capsule().stroke(selected ? dialTint : .clear, lineWidth: 1))
                                .foregroundStyle(selected ? dialTint : .primary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .padding(.horizontal)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .sensoryFeedback(.selection, trigger: session.plannedSeconds)
        }
    }

    private var todaySummary: some View {
        NavigationLink {
            FocusStatsScreen()
        } label: {
            HStack(spacing: 16) {
                Label("Today \(FocusFormat.duration(history.todaySeconds))", systemImage: "clock")
                if history.streak > 0 {
                    Label("\(history.streak)-day streak", systemImage: "flame.fill")
                        .foregroundStyle(.orange)
                }
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(palette.chip.opacity(0.6), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            NavigationLink {
                FocusStatsScreen()
            } label: {
                Image(systemName: "chart.bar")
            }
            .accessibilityLabel("Focus stats")
        }
        ToolbarItemGroup(placement: .topBarTrailing) {
            if session.isMidSession || session.phase.isBreak || session.round > 1 {
                Button {
                    session.reset()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .accessibilityLabel("Reset timer")
            }
            // Opens the app's single Settings screen on its Focus page; Back leads to the rest
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
            }
            .accessibilityLabel("Settings")
        }
    }

    private var noteSheetBinding: Binding<Bool> {
        Binding(
            get: { isVisible && session.pendingNoteRecordID != nil },
            set: { if !$0 { session.pendingNoteRecordID = nil } }
        )
    }

    // MARK: Timer

    private func playPause() {
        session.isRunning ? session.pause() : session.start()
        now = Date()
    }

    private func tick() {
        now = Date()
        session.completeIfDue()
    }

    private func startTicker() {
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { tick() }
        }
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func updateIdleTimer() {
        UIApplication.shared.isIdleTimerDisabled = isVisible && settings.keepAwake && session.isRunning
    }
}

// MARK: - Time entry

/// Sets the focus length with wheels instead of turning the dial.
struct TimeEntrySheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var hours: Int
    @State private var minutes: Int
    @State private var seconds: Int
    let onSet: (Int) -> Void

    init(seconds total: Int, onSet: @escaping (Int) -> Void) {
        _hours = State(initialValue: total / 3600)
        _minutes = State(initialValue: (total % 3600) / 60)
        _seconds = State(initialValue: total % 60)
        self.onSet = onSet
    }

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                wheel($hours, range: 0..<24, unit: "h")
                wheel($minutes, range: 0..<60, unit: "min")
                wheel($seconds, range: 0..<60, unit: "s")
            }
            .padding(.horizontal)
            .navigationTitle("Set Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Set") {
                        onSet(hours * 3600 + minutes * 60 + seconds)
                        dismiss()
                    }
                }
            }
        }
    }

    private func wheel(_ value: Binding<Int>, range: Range<Int>, unit: String) -> some View {
        Picker(unit, selection: value) {
            ForEach(range, id: \.self) { Text("\($0) \(unit)").tag($0) }
        }
        .pickerStyle(.wheel)
    }
}

// MARK: - Session note

/// "What did you work on?" after a focus session.
struct FocusNoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    let recordID: UUID
    @State private var note = ""
    @FocusState private var isFocused: Bool

    private var record: FocusRecord? { FocusHistory.shared.record(id: recordID) }

    var body: some View {
        NavigationStack {
            Form {
                if let record {
                    Section {
                        LabeledContent("Focused for", value: FocusFormat.duration(record.seconds))
                        if let name = record.habitName {
                            LabeledContent("Habit", value: name)
                        }
                    }
                }
                Section("What did you work on?") {
                    TextField("A few words, if you like", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                        .focused($isFocused)
                }
            }
            .navigationTitle("Session Complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        FocusHistory.shared.setNote(note, for: recordID)
                        dismiss()
                    }
                    .disabled(note.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { isFocused = true }
        }
    }
}

#Preview("Dark") {
    FocusScreen()
        .modelContainer(ModelContainer.previewContainer())
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    FocusScreen()
        .modelContainer(ModelContainer.previewContainer())
        .preferredColorScheme(.light)
}
