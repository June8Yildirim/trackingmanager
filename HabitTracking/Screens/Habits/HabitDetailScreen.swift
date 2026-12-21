//
//  HabitDetailScreen.swift
//  HabitTracking
//
//  One habit's history: streak ring, key numbers, a year of check-ins, this month's
//  calendar, recent notes, and Edit / Pause / Archive / Delete.
//

import SwiftUI
import SwiftData

struct HabitDetailScreen: View {
    let habit: Habit

    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var showingEdit = false
    @State private var confirmingDelete = false
    @State private var showingNote = false
    @State private var showingSkipDays = false
    @State private var month = Calendar.current.startOfMonth(for: Date())

    private var color: Color { habit.swiftUIColor }

    var body: some View {
        let done = habit.doneDays
        let skipped = habit.skippedDays
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                streakCard
                statsGrid(done: done)
                section("Last 12 months") {
                    YearHeatmap(doneDays: done, color: color, isScheduled: { habit.isDueDay($0, skipped: skipped) })
                }
                section("Calendar") {
                    MonthHeatmap(month: $month, doneDays: done, color: color,
                                 isScheduled: { habit.isDueDay($0, skipped: skipped) }, earliest: habit.startDate)
                    if !skipped.isEmpty {
                        Text("Skipped days are left blank and don't count as missed.")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary(for: colorScheme))
                    }
                }
                notesSection
                actions
            }
            .padding(16)
        }
        .background(Color.backgroundPrimary(for: colorScheme).ignoresSafeArea())
        .navigationTitle(habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            AddHabitView(habit: habit)
        }
        .sheet(isPresented: $showingNote) {
            CheckInNoteSheet(habit: habit, date: Date())
        }
        .sheet(isPresented: $showingSkipDays) {
            SkipDaysSheet(habit: habit)
        }
        .confirmationDialog("Delete \(habit.name)?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete Habit and History", role: .destructive) {
                dismiss()
                HabitManagement.delete(habit, context: modelContext)
            }
            if habit.status != .archived {
                Button("Archive Instead") {
                    HabitManagement.setStatus(.archived, for: habit, context: modelContext)
                }
            }
        } message: {
            Text("All \(habit.totalDone) check-ins will be deleted. Archiving hides the habit but keeps its history.")
        }
    }

    // MARK: Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 14) {
                HabitIconTile(icon: habit.icon, color: color, size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.title2.bold())
                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                    Text(habit.scheduleText)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                    HStack(spacing: 10) {
                        Label(habit.category.displayName, systemImage: habit.category.icon)
                        if habit.status == .paused { Label("Paused", systemImage: "pause.circle") }
                        if habit.status == .archived || habit.status == .completed {
                            Label("Archived", systemImage: "archivebox")
                        }
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(color)
                }
            }
            if let description = habit.habitDescription, !description.isEmpty {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
            }
            if !habit.tagList.isEmpty {
                TagChipsRow(tags: habit.tagList, tint: color)
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
            }
        }
        .padding(.top, 4)
    }

    private var streakCard: some View {
        let best = max(habit.longestStreak, habit.currentStreak)
        let progress = best > 0 ? Double(habit.currentStreak) / Double(best) : 0
        return HStack(spacing: 20) {
            ZStack {
                Circle().stroke(color.opacity(0.15), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color.gradient, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(habit.currentStreak)")
                        .font(.system(size: 38, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                    Text(habit.currentStreak == 1 ? "day" : "days")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary(for: colorScheme))
                }
            }
            .frame(width: 118, height: 118)
            VStack(alignment: .leading, spacing: 8) {
                Label("Current streak", systemImage: "flame.fill")
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                Text(streakMessage(best: best))
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func streakMessage(best: Int) -> String {
        if habit.currentStreak == 0 { return best > 0 ? "Your best is \(best) days. Start a new run today." : "Check it off today to start a streak." }
        if habit.currentStreak >= best { return "This is your best run yet. Keep it going!" }
        return "\(best - habit.currentStreak) more \(best - habit.currentStreak == 1 ? "day" : "days") to match your best of \(best)."
    }

    private func statsGrid(done: Set<Date>) -> some View {
        let rate30 = habit.completionRate(lastDays: 30, doneDays: done)
        let rateYear = habit.completionRate(lastDays: 365, doneDays: done)
        let percent: (Double?) -> String = { $0.map { "\(Int(($0 * 100).rounded()))%" } ?? "–" }
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            HabitStatTile(value: percent(rate30), label: "Last 30 days", icon: "chart.pie.fill", tint: color)
            HabitStatTile(value: percent(rateYear), label: "Last 12 months", icon: "calendar", tint: color)
            HabitStatTile(value: "\(done.count)", label: "Times done", icon: "checkmark.circle.fill", tint: color)
            HabitStatTile(value: "\(max(habit.longestStreak, habit.currentStreak))", label: "Best streak (days)", icon: "trophy.fill", tint: color)
            HabitStatTile(value: habit.startDate.formatted(.dateTime.month(.abbreviated).day().year()),
                          label: "Started", icon: "flag.fill", tint: color)
            HabitStatTile(value: lastDoneText(done), label: "Last done", icon: "clock.fill", tint: color)
        }
    }

    private func lastDoneText(_ done: Set<Date>) -> String {
        guard let last = done.max() else { return "Never" }
        let calendar = Calendar.current
        if calendar.isDateInToday(last) { return "Today" }
        if calendar.isDateInYesterday(last) { return "Yesterday" }
        return last.formatted(.dateTime.month(.abbreviated).day())
    }

    @ViewBuilder
    private var notesSection: some View {
        let entries = (habit.completions ?? [])
            .filter { $0.hasContext }
            .sorted { $0.date > $1.date }
            .prefix(8)
        section(entries.isEmpty ? "Notes" : "Recent notes") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(entries), id: \.id) { completion in
                    HStack(alignment: .top, spacing: 10) {
                        Text(completion.mood.flatMap(CheckInMood.init(rawValue:))?.emoji ?? "📝")
                            .font(.title3)
                            .accessibilityLabel(completion.mood.flatMap(CheckInMood.init(rawValue:))?.title ?? "Note")
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(completion.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(color)
                                if completion.status == .skipped {
                                    Text("Skipped").font(.caption2).foregroundStyle(.secondary)
                                } else if completion.status == .completed {
                                    Image(systemName: "checkmark").font(.caption2.weight(.bold)).foregroundStyle(color)
                                        .accessibilityLabel("Done")
                                }
                            }
                            if let note = completion.notes, !note.isEmpty {
                                Text(note)
                                    .foregroundStyle(Color.textPrimary(for: colorScheme))
                            }
                        }
                    }
                }
                Button {
                    showingNote = true
                } label: {
                    Label(HabitActions.completion(for: habit, on: Date())?.hasContext == true
                          ? "Edit Today's Note" : "Add a Note for Today", systemImage: "square.and.pencil")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(color)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if habit.status == .paused || habit.status == .archived || habit.status == .completed {
                actionButton(habit.status == .paused ? "Resume Habit" : "Restore Habit", icon: "play.circle") {
                    HabitManagement.setStatus(.active, for: habit, context: modelContext)
                }
            }
            if habit.isActiveStatus {
                actionButton("Skip Several Days…", icon: "calendar.badge.minus") {
                    showingSkipDays = true
                }
                actionButton("Pause Habit", icon: "pause.circle") {
                    HabitManagement.setStatus(.paused, for: habit, context: modelContext)
                }
            }
            if habit.status != .archived {
                actionButton("Archive Habit", icon: "archivebox") {
                    HabitManagement.setStatus(.archived, for: habit, context: modelContext)
                }
            }
            actionButton("Duplicate Habit", icon: "plus.square.on.square") {
                HabitManagement.duplicate(habit, context: modelContext)
            }
            actionButton("Delete Habit", icon: "trash", role: .destructive) {
                confirmingDelete = true
            }
            Text(habit.isActiveStatus
                 ? "Paused habits leave Home and stop reminding you. Archived habits are kept for your records."
                 : "Restoring brings the habit back to Home and its reminders.")
                .font(.footnote)
                .foregroundStyle(Color.textSecondary(for: colorScheme))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func actionButton(_ title: String, icon: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        Button(role: role, action: action) {
            Label(title, systemImage: icon)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .frame(minHeight: 48)
                .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .tint(role == .destructive ? .red : Color.textPrimary(for: colorScheme))
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
                .accessibilityAddTraits(.isHeader)
            content()
                .padding(14)
                .background(Color.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

// MARK: - Year heatmap

/// 53 weeks × 7 days, newest on the right, scrolled to today.
struct YearHeatmap: View {
    let doneDays: Set<Date>
    let color: Color
    let isScheduled: (Date) -> Bool
    var cell: CGFloat = 12
    var gap: CGFloat = 3

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let firstWeek = calendar.date(byAdding: .weekOfYear, value: -52, to: weekStart) ?? weekStart
        let doneInYear = doneDays.filter { $0 >= firstWeek }.count

        VStack(alignment: .leading, spacing: 8) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: gap) {
                        ForEach(0..<53, id: \.self) { week in
                            VStack(spacing: gap) {
                                ForEach(0..<7, id: \.self) { weekday in
                                    let day = calendar.date(byAdding: .day, value: week * 7 + weekday, to: firstWeek) ?? today
                                    RoundedRectangle(cornerRadius: 2.5)
                                        .fill(fill(for: day, today: today))
                                        .frame(width: cell, height: cell)
                                }
                            }
                            .id(week)
                        }
                    }
                }
                .onAppear { proxy.scrollTo(52, anchor: .trailing) }
            }
            HStack(spacing: 6) {
                Text("\(doneInYear) days done")
                Spacer()
                Text("Less")
                ForEach([0.12, 0.45, 1.0], id: \.self) { o in
                    RoundedRectangle(cornerRadius: 2).fill(color.opacity(o)).frame(width: 10, height: 10)
                }
                Text("Done")
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Done on \(doneInYear) days in the last 12 months")
    }

    private func fill(for day: Date, today: Date) -> Color {
        if day > today { return .clear }
        if doneDays.contains(day) { return color }
        return isScheduled(day) ? color.opacity(0.12) : Color.secondary.opacity(0.06)
    }
}

// MARK: - Month calendar

struct MonthHeatmap: View {
    @Binding var month: Date
    let doneDays: Set<Date>
    let color: Color
    let isScheduled: (Date) -> Bool
    let earliest: Date

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let days = calendar.range(of: .day, in: .month, for: month) ?? 1..<31
        let leading = (calendar.component(.weekday, from: month) - calendar.firstWeekday + 7) % 7
        let symbols = rotated(calendar.veryShortStandaloneWeekdaySymbols, by: calendar.firstWeekday - 1)
        let doneThisMonth = days.filter { day in
            calendar.date(byAdding: .day, value: day - 1, to: month).map { doneDays.contains($0) } ?? false
        }.count

        VStack(spacing: 10) {
            HStack {
                Button { step(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 36) }
                    .disabled(month <= calendar.startOfMonth(for: earliest))
                    .accessibilityLabel("Previous month")
                Spacer()
                VStack(spacing: 0) {
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(.subheadline.weight(.semibold))
                    Text("\(doneThisMonth) days done")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button { step(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 36) }
                    .disabled(month >= calendar.startOfMonth(for: today))
                    .accessibilityLabel("Next month")
            }
            .tint(color)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                }
                ForEach(0..<leading, id: \.self) { i in Color.clear.frame(height: 34).id("pad\(i)") }
                ForEach(Array(days), id: \.self) { dayNumber in
                    let day = calendar.date(byAdding: .day, value: dayNumber - 1, to: month) ?? month
                    let isDone = doneDays.contains(day)
                    let isToday = day == today
                    Text("\(dayNumber)")
                        .font(.footnote.weight(isDone ? .bold : .regular).monospacedDigit())
                        .foregroundStyle(isDone ? Color.white : (day > today ? Color.secondary.opacity(0.4) : Color.primary))
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background {
                            Circle()
                                .fill(isDone ? color : (isScheduled(day) && day <= today ? color.opacity(0.1) : .clear))
                        }
                        .overlay { if isToday { Circle().strokeBorder(color, lineWidth: 1.5) } }
                        .accessibilityLabel("\(day.formatted(date: .complete, time: .omitted)), \(isDone ? "done" : "not done")")
                }
            }
        }
    }

    private func step(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) {
            withAnimation(.snappy) { month = next }
        }
    }

    private func rotated(_ array: [String], by k: Int) -> [String] {
        guard !array.isEmpty else { return array }
        let k = ((k % array.count) + array.count) % array.count
        return Array(array[k...] + array[..<k])
    }
}

extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        self.date(from: dateComponents([.year, .month], from: date)) ?? startOfDay(for: date)
    }
}
