//
//  CheckInViews.swift
//  HabitTracking
//
//  Small shared pieces for check-in context (F-01), skipping days (F-02) and tags (F-57):
//  the note & mood sheet, the "skip several days" sheet, tag chips and the tag filter bar.
//

import SwiftUI
import SwiftData

// MARK: - Check-in mood (F-01)

/// How a single check-in felt, 1 (rough) to 5 (great). Separate from the day's mood log.
enum CheckInMood: Int, CaseIterable, Identifiable {
    case rough = 1, low, okay, good, great
    var id: Int { rawValue }

    var emoji: String {
        switch self {
        case .rough: "😣"
        case .low: "🙁"
        case .okay: "😐"
        case .good: "🙂"
        case .great: "😄"
        }
    }

    var title: String {
        switch self {
        case .rough: "Rough"
        case .low: "Low"
        case .okay: "Okay"
        case .good: "Good"
        case .great: "Great"
        }
    }
}

// MARK: - Note & mood sheet (F-01)

/// Add or edit a note and a mood on one day's check-in. Doesn't change whether it's done.
struct CheckInNoteSheet: View {
    let habit: Habit
    let date: Date

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var note: String
    @State private var mood: Int?
    @FocusState private var noteFocused: Bool

    init(habit: Habit, date: Date) {
        self.habit = habit
        self.date = date
        let record = HabitActions.completion(for: habit, on: date)
        _note = State(initialValue: record?.notes ?? "")
        _mood = State(initialValue: record?.mood)
    }

    private var hadContext: Bool { HabitActions.completion(for: habit, on: date)?.hasContext ?? false }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 6) {
                        ForEach(CheckInMood.allCases) { option in
                            let on = mood == option.rawValue
                            Button {
                                mood = on ? nil : option.rawValue
                            } label: {
                                VStack(spacing: 4) {
                                    Text(option.emoji).font(.title2)
                                    Text(option.title)
                                        .font(.caption2.weight(on ? .semibold : .regular))
                                        .foregroundStyle(on ? Color.primary : Color.secondary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .background(on ? habit.swiftUIColor.opacity(0.18) : Color.clear,
                                            in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(option.title)
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                    .sensoryFeedback(.selection, trigger: mood)
                } header: {
                    Text("How did it feel?")
                }

                Section {
                    TextField("What happened? e.g. ran with a friend", text: $note, axis: .vertical)
                        .lineLimit(3...8)
                        .focused($noteFocused)
                } header: {
                    Text("Note")
                } footer: {
                    Text("Notes stay on your iPhone and in your private iCloud. They show on the habit's detail page and in your export.")
                }

                if hadContext {
                    Section {
                        Button("Remove Note and Mood", role: .destructive) {
                            HabitActions.setContext(habit, note: nil, mood: nil, on: date)
                            try? modelContext.save()
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        HabitActions.setContext(habit, note: note, mood: mood, on: date)
                        try? modelContext.save()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - Skip several days (F-02)

/// Vacation mode: skip every scheduled day in a range so the streak survives.
struct SkipDaysSheet: View {
    let habit: Habit

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var start = Calendar.current.startOfDay(for: Date())
    @State private var end = Calendar.current.date(byAdding: .day, value: 6, to: Calendar.current.startOfDay(for: Date())) ?? Date()
    @State private var result: Int?

    private var dayCount: Int {
        let calendar = Calendar.current
        var count = 0
        var day = calendar.startOfDay(for: min(start, end))
        let last = calendar.startOfDay(for: max(start, end))
        while day <= last, count < 400 {
            if habit.isOnSchedule(day), !HabitActions.isDone(habit, on: day) { count += 1 }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return count
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("From", selection: $start, displayedComponents: .date)
                    DatePicker("Through", selection: $end, in: start..., displayedComponents: .date)
                } footer: {
                    Text("Skipped days don't break your streak and don't count as missed in reports. Days already done stay done. Reminders are off on skipped days.")
                }
            }
            .navigationTitle("Skip Days")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(dayCount == 1 ? "Skip 1 Day" : "Skip \(dayCount) Days") {
                        HabitActions.skipRange(habit, from: start, through: end)
                        try? modelContext.save()
                        Task { await NotificationManager.shared.refreshAll() }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(dayCount == 0)
                }
            }
            .onChange(of: start) { _, newStart in
                if end < newStart { end = newStart }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Tags (F-57)

/// Tags as small capsules; optionally with a remove button.
struct TagChipsRow: View {
    let tags: [String]
    var removable = false
    var tint: Color = .secondary
    var onRemove: (String) -> Void = { _ in }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(tags, id: \.self) { tag in
                    HStack(spacing: 4) {
                        Text("#\(tag)")
                        if removable {
                            Button {
                                onRemove(tag)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Remove tag \(tag)")
                        }
                    }
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(tint.opacity(0.14), in: Capsule())
                }
            }
        }
        .scrollDisabled(!removable && tags.count < 4)
    }
}

/// "All · #Work · #Health" chips that filter a list by one tag.
struct TagFilterBar: View {
    let tags: [String]
    @Binding var selection: String?
    var ink: Color = .primary

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                chip("All", isOn: selection == nil) { selection = nil }
                ForEach(tags, id: \.self) { tag in
                    chip("#\(tag)", isOn: selection?.caseInsensitiveCompare(tag) == .orderedSame) {
                        selection = selection?.caseInsensitiveCompare(tag) == .orderedSame ? nil : tag
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func chip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 12)
                .frame(minHeight: 32)
                .background(isOn ? ink : ink.opacity(0.1), in: Capsule())
                .foregroundStyle(isOn ? AnyShapeStyle(.background) : AnyShapeStyle(ink))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

extension Habit {
    /// Whether the habit carries the tag (case-insensitive).
    func hasTag(_ tag: String?) -> Bool {
        guard let tag else { return true }
        return tagList.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
    }
}
