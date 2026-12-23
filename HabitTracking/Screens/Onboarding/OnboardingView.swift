//
//  OnboardingView.swift
//  HabitTracking
//
//  First-run tour: welcome → goals → starter habits → reminders. It replaces the old
//  sample data for new users, so they start with habits they actually chose.
//  Replay it from Settings → "Show the welcome tour".
//

import SwiftUI
import SwiftData

/// A ready-made habit offered during onboarding.
struct StarterHabit: Identifiable, Hashable {
    let name: String
    let category: HabitCategory
    let type: HabitType
    let target: Int
    let unit: String?
    let icon: String
    let colorHex: String

    var id: String { name }

    /// The part of the day the template fits best, for the Habits tab's bands.
    var timeOfDay: HabitTimeOfDay {
        switch name {
        case "Walk", "Stretch", "Meditate", "Take vitamins", "Yoga", "Breathe", "Eat a vegetable": .morning
        case "Deep work", "Study", "Learn a language", "Strength training", "Exercise", "Tidy up": .afternoon
        case "Read", "Journal", "Gratitude", "Plan tomorrow", "Sleep by 11 PM", "Floss", "Call a friend",
             "Time with family", "Practice music", "Track spending", "Less screen time": .evening
        default: .anytime
        }
    }

    var detail: String {
        switch type {
        case .boolean: "Every day"
        default: "\(target) \(unit ?? "") a day"
        }
    }

    func makeHabit() -> Habit {
        let habit = Habit(name: name, category: category, frequency: .daily, type: type,
                          targetValue: target, unit: unit, colorHex: colorHex, icon: icon)
        habit.status = .active
        habit.timeOfDay = timeOfDay
        return habit
    }

    static let all: [StarterHabit] = [
        .init(name: "Drink water", category: .health, type: .numeric, target: 8, unit: "glasses", icon: "drop.fill", colorHex: "#007AFF"),
        .init(name: "Eat a vegetable", category: .health, type: .boolean, target: 1, unit: nil, icon: "carrot.fill", colorHex: "#34C759"),
        .init(name: "Sleep by 11 PM", category: .health, type: .boolean, target: 1, unit: nil, icon: "bed.double.fill", colorHex: "#5E5CE6"),
        .init(name: "Exercise", category: .fitness, type: .duration, target: 30, unit: "minutes", icon: "figure.run", colorHex: "#FF3B30"),
        .init(name: "Walk", category: .fitness, type: .duration, target: 20, unit: "minutes", icon: "figure.walk", colorHex: "#FF9500"),
        .init(name: "Stretch", category: .fitness, type: .boolean, target: 1, unit: nil, icon: "figure.flexibility", colorHex: "#FF6B6B"),
        .init(name: "Deep work", category: .productivity, type: .duration, target: 60, unit: "minutes", icon: "brain.head.profile", colorHex: "#0A84FF"),
        .init(name: "Plan tomorrow", category: .productivity, type: .boolean, target: 1, unit: nil, icon: "checklist", colorHex: "#64D2FF"),
        .init(name: "Read", category: .learning, type: .duration, target: 20, unit: "minutes", icon: "book.fill", colorHex: "#5856D6"),
        .init(name: "Learn a language", category: .learning, type: .duration, target: 15, unit: "minutes", icon: "character.bubble.fill", colorHex: "#AF52DE"),
        .init(name: "Meditate", category: .mindfulness, type: .duration, target: 10, unit: "minutes", icon: "leaf.fill", colorHex: "#30B0C7"),
        .init(name: "Journal", category: .mindfulness, type: .boolean, target: 1, unit: nil, icon: "pencil.and.scribble", colorHex: "#A2845E"),
        .init(name: "Gratitude", category: .mindfulness, type: .boolean, target: 1, unit: nil, icon: "heart.fill", colorHex: "#FF2D55"),
        .init(name: "Call a friend", category: .social, type: .boolean, target: 1, unit: nil, icon: "phone.fill", colorHex: "#32D74B"),
        .init(name: "Create something", category: .creativity, type: .duration, target: 20, unit: "minutes", icon: "paintbrush.pointed.fill", colorHex: "#FFCC00"),
        // More templates for the New Habit form (onboarding suggests the first of each goal)
        .init(name: "Take vitamins", category: .health, type: .boolean, target: 1, unit: nil, icon: "pills.fill", colorHex: "#FF9500"),
        .init(name: "Floss", category: .health, type: .boolean, target: 1, unit: nil, icon: "mouth.fill", colorHex: "#64D2FF"),
        .init(name: "No sugar", category: .health, type: .boolean, target: 1, unit: nil, icon: "birthday.cake.fill", colorHex: "#FF2D55"),
        .init(name: "Strength training", category: .fitness, type: .duration, target: 30, unit: "minutes", icon: "dumbbell.fill", colorHex: "#FF3B30"),
        .init(name: "Yoga", category: .fitness, type: .duration, target: 15, unit: "minutes", icon: "figure.mind.and.body", colorHex: "#AF52DE"),
        .init(name: "Less screen time", category: .productivity, type: .boolean, target: 1, unit: nil, icon: "iphone.slash", colorHex: "#8E8E93"),
        .init(name: "Tidy up", category: .productivity, type: .duration, target: 10, unit: "minutes", icon: "sparkles", colorHex: "#30B0C7"),
        .init(name: "Study", category: .learning, type: .duration, target: 30, unit: "minutes", icon: "graduationcap.fill", colorHex: "#5856D6"),
        .init(name: "Breathe", category: .mindfulness, type: .duration, target: 5, unit: "minutes", icon: "wind", colorHex: "#30B0C7"),
        .init(name: "Time with family", category: .social, type: .boolean, target: 1, unit: nil, icon: "house.fill", colorHex: "#FF9500"),
        .init(name: "Practice music", category: .creativity, type: .duration, target: 20, unit: "minutes", icon: "music.note", colorHex: "#FF2D55"),
        .init(name: "Track spending", category: .finance, type: .boolean, target: 1, unit: nil, icon: "dollarsign.circle.fill", colorHex: "#34C759"),
    ]
}

struct OnboardingView: View {
    static let completedKey = "onboarding.completed"

    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Closes onboarding.
    var onFinish: () -> Void = {}

    @State private var step = Step.welcome
    @State private var goals: Set<HabitCategory> = []
    @State private var picked: Set<StarterHabit> = []
    @State private var remindersOn = true
    @State private var reminderTime = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var isFinishing = false

    private enum Step: Int, CaseIterable {
        case welcome, goals, habits, reminders
    }

    private static let goalOptions: [HabitCategory] =
        [.health, .fitness, .productivity, .learning, .mindfulness, .social, .creativity]

    private var suggestions: [StarterHabit] {
        let chosen = goals.isEmpty ? Set(Self.goalOptions) : goals
        return StarterHabit.all.filter { chosen.contains($0.category) }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Group {
                switch step {
                case .welcome: welcome
                case .goals: goalsStep
                case .habits: habitsStep
                case .reminders: remindersStep
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                                              removal: .move(edge: .leading).combined(with: .opacity)))
            footer
        }
        .background(Color.backgroundPrimary(for: colorScheme).ignoresSafeArea())
        .interactiveDismissDisabled()
        .tint(Color.accent)
    }

    // MARK: Chrome

    private var header: some View {
        HStack {
            if step != .welcome {
                Button {
                    go(to: Step(rawValue: step.rawValue - 1) ?? .welcome)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Back")
            }
            Spacer()
            if step != .welcome {
                // Lets someone who already has habits on another device skip straight in
                Button("Skip") { finish(addHabits: false) }
                    .frame(minHeight: 44)
            }
        }
        .padding(.horizontal)
        .frame(height: 52)
        .overlay {
            if step != .welcome {
                HStack(spacing: 6) {
                    ForEach(Step.allCases.dropFirst(), id: \.self) { s in
                        Capsule()
                            .fill(s.rawValue <= step.rawValue ? Color.accent : Color.secondary.opacity(0.25))
                            .frame(width: s == step ? 22 : 8, height: 8)
                    }
                }
                .accessibilityElement()
                .accessibilityLabel("Step \(step.rawValue) of \(Step.allCases.count - 1)")
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            Button(action: primaryAction) {
                Text(primaryTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 16))
            .disabled(isFinishing)

            if step == .reminders {
                Button("Not now") {
                    remindersOn = false
                    finish(addHabits: true)
                }
                .frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }

    private var primaryTitle: String {
        switch step {
        case .welcome: "Get started"
        case .goals: goals.isEmpty ? "Show me everything" : "Continue"
        case .habits: picked.isEmpty ? "Skip for now" : "Add \(picked.count) \(picked.count == 1 ? "habit" : "habits")"
        case .reminders: remindersOn ? "Turn on reminders" : "Finish"
        }
    }

    private func primaryAction() {
        switch step {
        case .welcome: go(to: .goals)
        case .goals:
            // Pre-pick the first suggestion of each chosen goal (up to 3) so the next step isn't empty
            if picked.isEmpty {
                var seen = Set<HabitCategory>()
                picked = Set(suggestions.filter { seen.insert($0.category).inserted }.prefix(3))
            }
            go(to: .habits)
        case .habits:
            if picked.isEmpty { finish(addHabits: false) } else { go(to: .reminders) }
        case .reminders: finish(addHabits: true)
        }
    }

    private func go(to next: Step) {
        withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.85)) { step = next }
    }

    // MARK: Steps

    private var welcome: some View {
        VStack(spacing: 28) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 76))
                .foregroundStyle(Color.accent.gradient)
                .symbolEffect(.bounce, options: .nonRepeating)
                .accessibilityHidden(true)
            VStack(spacing: 10) {
                Text("Build habits that stick")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                Text("Small daily steps, tracked in one place.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(alignment: .leading, spacing: 18) {
                feature("checkmark.circle.fill", "Check off habits", "One tap a day, with streaks to keep you going.")
                feature("timer", "Focus timer", "Pomodoro rounds that count toward your habits.")
                feature("heart.text.square.fill", "Mood & reports", "See how your habits shape your days.")
            }
            .padding(.top, 8)
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    private func feature(_ icon: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.accent)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var goalsStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                stepTitle("What do you want to work on?", "Pick any that apply.")
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(Self.goalOptions, id: \.self) { goal in
                        let isOn = goals.contains(goal)
                        Button {
                            if isOn { goals.remove(goal) } else { goals.insert(goal) }
                            picked.removeAll()
                        } label: {
                            VStack(spacing: 10) {
                                Image(systemName: goalIcon(goal))
                                    .font(.title)
                                Text(goal.rawValue.capitalized)
                                    .font(.subheadline.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity, minHeight: 96)
                            .foregroundStyle(isOn ? Color.white : Color.primary)
                            .background(isOn ? Color.accent : Color.secondary.opacity(0.1),
                                        in: RoundedRectangle(cornerRadius: 18))
                        }
                        .buttonStyle(.plain)
                        .sensoryFeedback(.selection, trigger: isOn)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }
            .padding(24)
        }
    }

    private var habitsStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                stepTitle("Pick a few to start", "Start small. You can add, edit or remove habits any time.")
                VStack(spacing: 10) {
                    ForEach(suggestions) { starter in
                        let isOn = picked.contains(starter)
                        Button {
                            if isOn { picked.remove(starter) } else { picked.insert(starter) }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: starter.icon)
                                    .font(.title3)
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color(hex: starter.colorHex).gradient, in: Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(starter.name).font(.headline)
                                    Text(starter.detail).font(.subheadline).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(isOn ? Color.accent : Color.secondary)
                            }
                            .padding(12)
                            .background(Color.secondary.opacity(isOn ? 0.14 : 0.07), in: RoundedRectangle(cornerRadius: 16))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .sensoryFeedback(.selection, trigger: isOn)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }
            .padding(24)
        }
    }

    private var remindersStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            stepTitle("Get a gentle nudge", "People who set a reminder are far more likely to keep a habit going.")
            VStack(spacing: 0) {
                Toggle("Daily reminder", isOn: $remindersOn.animation())
                    .padding()
                if remindersOn {
                    Divider().padding(.leading)
                    DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                        .padding()
                }
            }
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
            Text("Reminders skip habits you've already done that day. Change the time for each habit later.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(24)
    }

    private func stepTitle(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.title.bold())
            Text(subtitle).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func goalIcon(_ goal: HabitCategory) -> String {
        switch goal {
        case .health: "heart.fill"
        case .fitness: "figure.run"
        case .productivity: "bolt.fill"
        case .learning: "book.fill"
        case .mindfulness: "leaf.fill"
        case .social: "person.2.fill"
        case .creativity: "paintpalette.fill"
        default: "star.fill"
        }
    }

    // MARK: Finish

    private func finish(addHabits: Bool) {
        guard !isFinishing else { return }
        isFinishing = true
        let starters = addHabits ? StarterHabit.all.filter { picked.contains($0) } : []
        let wantsReminders = addHabits && remindersOn && !starters.isEmpty
        var existing = (try? modelContext.fetch(FetchDescriptor<Habit>())) ?? []
        for starter in starters {
            let habit = starter.makeHabit()
            habit.colorHex = HabitColors.pick(preferred: habit.colorHex, avoiding: existing).hex
            existing.append(habit)
            if wantsReminders {
                habit.isReminderEnabled = true
                habit.reminderTime = reminderTime
            }
            modelContext.insert(habit)
        }
        try? modelContext.save()
        // Close first: iOS can take its time over permission and scheduling, and waiting for it
        // here left people stuck on this screen
        onFinish()
        Task {
            if wantsReminders { await NotificationManager.shared.requestAuthorization() }
            await NotificationManager.shared.refreshAll()
        }
    }
}

#Preview {
    OnboardingView()
        .modelContainer(ModelContainer.previewContainer())
}
