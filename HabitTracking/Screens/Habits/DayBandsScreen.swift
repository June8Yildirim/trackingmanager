//
//  DayBandsScreen.swift
//  HabitTracking
//
//  The Habits tab: today as bands of colour, Morning (sunny yellow), Afternoon (sky blue),
//  Evening (night navy) and Anytime, each holding the habits for that part of the day.
//  Check habits off right in the band; counted habits fill a row of glasses.
//  Week and Month show the same habits on a calendar (`HabitCalendarView`).
//  The full collection (filters, pause/archive, details) is one tap away under "All habits".
//

import SwiftUI
import SwiftData
import WidgetKit

struct DayBandsScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \Habit.createdAt) private var habits: [Habit]

    @AppStorage("habits.viewMode") private var mode = HabitsViewMode.day
    @State private var showingAddHabit = false
    @State private var showingAllHabits = false
    @State private var editingHabit: Habit?
    @State private var noteHabit: Habit?
    @State private var skipDaysHabit: Habit?
    @State private var selectedTag: String?
    @State private var checkTrigger = 0

    private var today: Date { Date() }

    /// Active habits due today, in the order the user set on "All habits".
    private var todaysHabits: [Habit] {
        HabitOrdering.sorted(habits.filter { $0.isActiveStatus && $0.isScheduledForDate(today) && $0.hasTag(selectedTag) },
                             by: .custom, snapshots: [:])
    }

    private func habits(in band: HabitTimeOfDay) -> [Habit] {
        todaysHabits
            .filter { $0.timeOfDay == band }
            .sorted { lhs, rhs in
                // Timed habits in time order, untimed after them
                switch (time(of: lhs), time(of: rhs)) {
                case let (l?, r?): return l < r
                case (_?, nil): return true
                default: return false
                }
            }
    }

    /// Minutes after midnight of a habit's reminder, for ordering and the time column.
    private func time(of habit: Habit) -> Int? {
        guard habit.isReminderEnabled, let t = habit.reminderTime else { return nil }
        let parts = Calendar.current.dateComponents([.hour, .minute], from: t)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                Picker("View", selection: $mode) {
                    ForEach(HabitsViewMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                if mode == .day {
                    bands
                } else {
                    HabitCalendarView(habits: habits, showsWholeMonth: mode == .month,
                                      onToggle: { toggle($0, on: $1) },
                                      onTimer: openTimer,
                                      onEdit: { editingHabit = $0 },
                                      onAdd: { showingAddHabit = true },
                                      onShowAll: { showingAllHabits = true })
                }
            }
            .scrollIndicators(.hidden)
            .background(Color.backgroundPrimary(for: colorScheme).ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sensoryFeedback(.success, trigger: checkTrigger)
            .sheet(isPresented: $showingAddHabit) { AddHabitView() }
            .sheet(item: $editingHabit) { AddHabitView(habit: $0) }
            .sheet(item: $noteHabit) { CheckInNoteSheet(habit: $0, date: today) }
            .sheet(item: $skipDaysHabit) { SkipDaysSheet(habit: $0) }
            .sheet(isPresented: $showingAllHabits) { AllHabitScreen(showsDoneButton: true) }
        }
    }

    private var bands: some View {
        TimelineView(.everyMinute) { context in
            let now = context.date
            let current = HabitTimeOfDay.band(for: now)
            VStack(spacing: 0) {
                ForEach(bandsToShow, id: \.self) { band in
                    DayBand(band: band,
                            habits: habits(in: band),
                            isNow: band == current,
                            now: now,
                            isFirst: band == bandsToShow.first,
                            header: band == bandsToShow.first ? AnyView(header) : nil,
                            time: time(of:),
                            onToggle: { toggle($0, on: today) },
                            onSetCount: setCount,
                            onTimer: openTimer,
                            onEdit: { editingHabit = $0 },
                            onNote: { noteHabit = $0 },
                            onSkip: skip,
                            onSkipDays: { skipDaysHabit = $0 })
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            .padding(.horizontal, 10)
            .padding(.top, 4)
        }
    }

    /// Morning, Afternoon and Evening always (so the day keeps its shape); Anytime only when used.
    private var bandsToShow: [HabitTimeOfDay] {
        let anytime = habits(in: .anytime).isEmpty ? [] : [HabitTimeOfDay.anytime]
        return [.morning, .afternoon, .evening] + anytime
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
        HStack(alignment: .center) {
            Text(today.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.subheadline.weight(.semibold))
            Spacer()
            Button { showingAllHabits = true } label: {
                Image(systemName: "square.stack")
                    .font(.title3.weight(.semibold))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("All habits")
            Button { showingAddHabit = true } label: {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Add habit")
        }
        if !todaysTags.isEmpty {
            TagFilterBar(tags: todaysTags, selection: $selectedTag, ink: DayBand.navy)
        }
        }
        .foregroundStyle(DayBand.navy)
    }

    // MARK: Actions

    private func toggle(_ habit: Habit, on day: Date) {
        // Past days are logged at noon, clear of any day boundary
        let date = Calendar.app.isDateInToday(day) ? Date() : day.addingTimeInterval(12 * 3600)
        let wasDone = HabitActions.isDone(habit, on: date)
        withAnimation(reduceMotion ? nil : .snappy) {
            // Counted habits go up by one per tap; a tap on a finished habit clears the day
            if wasDone || habit.type == .duration {
                HabitActions.toggleDone(habit, on: date)
            } else {
                HabitActions.quickLog(habit, on: date)
            }
        }
        save()
        if !wasDone, HabitActions.isDone(habit, on: date) { checkTrigger += 1 }
    }

    /// Counted habits: sets today's count to exactly `count` (0 clears the day).
    private func setCount(_ habit: Habit, _ count: Int) {
        let target = min(max(0, count), 99_999)
        guard target != HabitActions.progress(habit, on: today).value else { return }
        let wasDone = HabitActions.isDone(habit, on: today)
        withAnimation(reduceMotion ? nil : .snappy) {
            HabitActions.setValue(habit, to: target, on: today)
        }
        save()
        if !wasDone, HabitActions.isDone(habit, on: today) { checkTrigger += 1 }
    }

    /// Skips today, or undoes the skip.
    private func skip(_ habit: Habit, _ skipped: Bool) {
        withAnimation(reduceMotion ? nil : .snappy) {
            HabitActions.setSkipped(habit, skipped, on: today)
        }
        save()
        Task { await NotificationManager.shared.refreshAll() }
    }

    /// Tags used by today's habits (filter chips appear only when there are some).
    private var todaysTags: [String] {
        Habit.cleanTags(habits.filter { $0.isActiveStatus && $0.isScheduledForDate(today) }.flatMap(\.tagList))
    }

    private func openTimer(_ habit: Habit) {
        let session = FocusSession.shared
        if !session.isMidSession { session.focusHabitID = habit.id }
        AppRouter.shared.openFocusTimer()
    }

    private func save() {
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - A band

private struct DayBand: View {
    let band: HabitTimeOfDay
    let habits: [Habit]
    let isNow: Bool
    let now: Date
    let isFirst: Bool
    let header: AnyView?
    let time: (Habit) -> Int?
    let onToggle: (Habit) -> Void
    let onSetCount: (Habit, Int) -> Void
    let onTimer: (Habit) -> Void
    let onEdit: (Habit) -> Void
    let onNote: (Habit) -> Void
    let onSkip: (Habit, Bool) -> Void
    let onSkipDays: (Habit) -> Void

    static let navy = Color(red: 0.11, green: 0.13, blue: 0.25)
    static let cream = Color(red: 0.98, green: 0.92, blue: 0.75)

    private var background: Color {
        switch band {
        case .morning: Color(red: 1.0, green: 0.86, blue: 0.53)
        case .afternoon: Color(red: 0.66, green: 0.85, blue: 0.95)
        case .evening: Color(red: 0.11, green: 0.13, blue: 0.25)
        case .anytime: Color(red: 0.93, green: 0.90, blue: 0.85)
        }
    }

    private var ink: Color { band == .evening ? Self.cream : Self.navy }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let header { header }
            HStack(alignment: .firstTextBaseline) {
                Text(band.title)
                    .font(.system(size: 30, weight: .heavy))
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if isNow {
                    Text("Now, \(now.formatted(date: .omitted, time: .shortened))")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(band == .evening ? Self.navy : .white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(band == .evening ? Self.cream : Self.navy, in: Capsule())
                }
            }
            if habits.isEmpty {
                Text(emptyText)
                    .font(.subheadline)
                    .opacity(0.6)
                    .padding(.bottom, 4)
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(habits) { habit in
                        BandRow(habit: habit, ink: ink, band: band, time: time(habit),
                                onToggle: onToggle, onSetCount: onSetCount, onTimer: onTimer,
                                onUnskip: { onSkip($0, false) })
                            .contextMenu {
                                Button { onNote(habit) } label: {
                                    Label(HabitActions.completion(for: habit, on: Date())?.hasContext == true
                                          ? "Edit Note" : "Add Note", systemImage: "square.and.pencil")
                                }
                                if HabitActions.isSkipped(habit) {
                                    Button { onSkip(habit, false) } label: { Label("Undo Skip", systemImage: "arrow.uturn.backward") }
                                } else if !HabitActions.isDone(habit) {
                                    Button { onSkip(habit, true) } label: { Label("Skip Today", systemImage: "forward") }
                                }
                                Button { onSkipDays(habit) } label: { Label("Skip Several Days…", systemImage: "calendar.badge.minus") }
                                Divider()
                                Button { onEdit(habit) } label: { Label("Edit Habit", systemImage: "pencil") }
                            }
                    }
                }
            }
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 22)
        .padding(.top, isFirst ? 18 : 24)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: band == .anytime ? 0 : 150, alignment: .top)
        .background { decoration }
        .background(background)
        .clipped()
    }

    private var emptyText: String {
        switch band {
        case .morning: "Nothing planned this morning."
        case .afternoon: "A free afternoon."
        case .evening: "A quiet evening."
        case .anytime: ""
        }
    }

    /// The sun peeking in on the morning band, the moon on the evening band.
    @ViewBuilder
    private var decoration: some View {
        switch band {
        case .morning:
            Circle()
                .fill(Color(red: 1.0, green: 0.76, blue: 0.27))
                .frame(width: 170, height: 170)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .offset(x: 70, y: 30)
                .accessibilityHidden(true)
        case .evening:
            Image(systemName: "moon.fill")
                .font(.system(size: 52))
                .foregroundStyle(Self.cream)
                .rotationEffect(.degrees(-20))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, 18)
                .padding(.trailing, 26)
                .accessibilityHidden(true)
        default:
            EmptyView()
        }
    }
}

// MARK: - A habit in a band

private struct BandRow: View {
    let habit: Habit
    let ink: Color
    let band: HabitTimeOfDay
    let time: Int?
    let onToggle: (Habit) -> Void
    let onSetCount: (Habit, Int) -> Void
    let onTimer: (Habit) -> Void
    let onUnskip: (Habit) -> Void

    private var progress: (value: Int, target: Int) { HabitActions.progress(habit) }
    private var isDone: Bool { HabitActions.isDone(habit) }
    private var isSkipped: Bool { HabitActions.isSkipped(habit) }
    /// Counted habits with a small target get a row of glasses to tap.
    /// Counted habits get a layout that suits their target:
    /// up to 8 → tappable units (glasses for drinks, the habit's icon otherwise),
    /// 9–30 → a segmented bar with − / +, over 30 → a bar with +1 / +5 / +10.
    private var usesGlasses: Bool { habit.type == .numeric }

    private enum CountStyle { case units, segments, quickAdd }
    private var countStyle: CountStyle {
        switch habit.targetValue {
        case ...8: .units
        case 9...30: .segments
        default: .quickAdd
        }
    }

    @State private var typingCount = false
    @State private var typedCount = ""

    /// Water, coffee, tea… by unit, name or icon.
    private var isDrink: Bool {
        // Whole words only, so "Team meeting" isn't mistaken for tea
        let words = Set("\(habit.name) \(habit.unit ?? "")".lowercased()
            .split { !$0.isLetter }
            // Each word as written plus its possible singulars ("glasses" → "glass", "cups" → "cup")
            .flatMap { word -> [String] in
                let w = String(word)
                var forms = [w]
                if w.hasSuffix("s") { forms.append(String(w.dropLast())) }
                if w.hasSuffix("es") { forms.append(String(w.dropLast(2))) }
                return forms
            })
        let drinkWords: Set = ["glass", "cup", "bottle", "water", "drink", "coffee", "tea", "juice", "ml", "litre", "liter", "smoothie"]
        let drinkIcons = ["drop", "cup", "waterbottle", "mug", "wineglass"]
        return !words.isDisjoint(with: drinkWords) || drinkIcons.contains { habit.icon.contains($0) }
    }

    var body: some View {
        if isSkipped {
            skippedRow
        } else {
            activeRow
        }
    }

    /// A skipped habit: faded, with a quick way back (F-02).
    private var skippedRow: some View {
        HStack(spacing: 10) {
            timeLabel
            Image(systemName: "forward.fill")
                .font(.subheadline)
                .frame(width: 30)
                .accessibilityHidden(true)
            Text(habit.name)
                .font(.headline)
                .lineLimit(1)
            Text("Skipped")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(ink.opacity(0.12), in: Capsule())
            Spacer(minLength: 4)
            Button("Undo") { onUnskip(habit) }
                .font(.subheadline.weight(.semibold))
                .frame(minHeight: 44)
                .buttonStyle(.plain)
                .accessibilityLabel("Undo skip for \(habit.name)")
        }
        .opacity(0.6)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var activeRow: some View {
        if usesGlasses {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    timeLabel
                    Text(habit.name).font(.headline)
                    Spacer()
                    countLabel
                }
                switch countStyle {
                case .units:
                    // Tap a unit to fill up to it; tap the last filled one to empty it
                    GlassRow(filled: progress.value, total: habit.targetValue, ink: ink,
                             icon: isDrink ? nil : habit.icon, unitName: habit.unit) { n in
                        onSetCount(habit, n == progress.value ? n - 1 : n)
                    }
                case .segments:
                    HStack(spacing: 12) {
                        SegmentBar(filled: progress.value, total: habit.targetValue, ink: ink)
                        stepButton("minus", "One less") { onSetCount(habit, progress.value - 1) }
                            .disabled(progress.value == 0)
                        stepButton("plus", "One more") { onSetCount(habit, progress.value + 1) }
                    }
                case .quickAdd:
                    VStack(alignment: .leading, spacing: 10) {
                        CountBar(value: progress.value, total: habit.targetValue, ink: ink)
                        HStack(spacing: 8) {
                            ForEach([1, 5, 10], id: \.self) { step in
                                Button {
                                    onSetCount(habit, progress.value + step)
                                } label: {
                                    Text("+\(step)")
                                        .font(.subheadline.weight(.bold).monospacedDigit())
                                        .padding(.horizontal, 14)
                                        .frame(minHeight: 36)
                                        .background(ink.opacity(0.12), in: Capsule())
                                        .overlay(Capsule().strokeBorder(ink.opacity(0.35), lineWidth: 1))
                                        .contentShape(Capsule())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Add \(step)")
                            }
                            Spacer()
                            if progress.value > 0 {
                                stepButton("arrow.uturn.backward", "Undo one") { onSetCount(habit, progress.value - 1) }
                            }
                        }
                    }
                }
            }
            .accessibilityElement(children: .contain)
            .sensoryFeedback(.selection, trigger: progress.value)
            .alert("\(habit.name) today", isPresented: $typingCount) {
                TextField("Amount", text: $typedCount)
                    .keyboardType(.numberPad)
                Button("Save") {
                    if let value = Int(typedCount.trimmingCharacters(in: .whitespaces)) { onSetCount(habit, value) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("How many \(habit.unit ?? "") so far? Your goal is \(habit.targetValue).")
            }
        } else {
            HStack(spacing: 14) {
                timeLabel
                checkButton
                Text(habit.name)
                    .font(.headline)
                    .strikethrough(isDone && habit.type == .boolean, color: ink.opacity(0.5))
                    .opacity(isDone ? 0.75 : 1)
                Spacer(minLength: 8)
                Text(detail)
                    .font(.subheadline)
                    .opacity(0.8)
                    .lineLimit(1)
            }
        }
    }

    /// "12 of 20 pages". Touch and hold to type an exact amount.
    private var countLabel: some View {
        Text("\(progress.value) of \(progress.target) \(habit.unit ?? "")")
            .font(.subheadline.monospacedDigit())
            .opacity(0.8)
            .contentTransition(.numericText())
            .animation(.snappy, value: progress.value)
            .onLongPressGesture {
                typedCount = "\(progress.value)"
                typingCount = true
            }
            .accessibilityHint("Touch and hold to type an amount")
            .accessibilityAction(named: "Type an amount") {
                typedCount = "\(progress.value)"
                typingCount = true
            }
    }

    private func stepButton(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .frame(width: 40, height: 40)
                .background(ink.opacity(0.12), in: Circle())
                .overlay(Circle().strokeBorder(ink.opacity(0.35), lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    @ViewBuilder
    private var timeLabel: some View {
        if let time {
            Text(String(format: "%d:%02d", time / 60, time % 60))
                .font(.subheadline.monospacedDigit())
                .opacity(0.8)
                .frame(width: 46, alignment: .leading)
        }
    }

    private var checkButton: some View {
        Button {
            if habit.type == .duration { onTimer(habit) } else { onToggle(habit) }
        } label: {
            ZStack {
                Circle().strokeBorder(ink.opacity(0.85), lineWidth: 2)
                if isDone {
                    Circle().fill(ink)
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(band == .evening ? DayBand.navy : .white)
                        .transition(.scale.combined(with: .opacity))
                } else if habit.type == .duration {
                    // Minutes so far, as a ring; tap to time it
                    Circle()
                        .trim(from: 0, to: CGFloat(min(1, Double(progress.value) / Double(max(progress.target, 1)))))
                        .stroke(ink, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Image(systemName: "play.fill")
                        .font(.system(size: 9, weight: .bold))
                }
            }
            .frame(width: 28, height: 28)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(habit.name)
        .accessibilityValue(isDone ? "Done" : (habit.type == .duration ? "\(progress.value) of \(progress.target) minutes" : "Not done"))
        .accessibilityHint(habit.type == .duration ? "Opens the focus timer" : "Checks it off")
    }

    private var detail: String {
        switch habit.type {
        case .duration:
            return "\(progress.value) of \(progress.target) min"
        case .numeric:
            return "\(progress.value) of \(progress.target) \(habit.unit ?? "")"
        default:
            if let description = habit.habitDescription, !description.isEmpty {
                return description
            }
            return habit.unit.map { "\(habit.targetValue) \($0)" } ?? ""
        }
    }
}

// MARK: - Glasses

/// A row of tappable units for counted habits; tap one to fill up to it.
/// Drinks show glasses filling with water; other habits show their own icon, solid when done.
private struct GlassRow: View {
    let filled: Int
    let total: Int
    let ink: Color
    /// nil = glasses.
    var icon: String? = nil
    var unitName: String? = nil
    let onTap: (Int) -> Void

    var body: some View {
        HStack(spacing: 10) {
            ForEach(1...max(total, 1), id: \.self) { n in
                Button { onTap(n) } label: {
                    unit(n)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                        .animation(.snappy, value: filled)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(unitName.map { $0.capitalized } ?? (icon == nil ? "Glass" : "Item")) \(n)")
                .accessibilityAddTraits(n <= filled ? .isSelected : [])
            }
        }
    }

    @ViewBuilder
    private func unit(_ n: Int) -> some View {
        if let icon {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(ink)
                .opacity(n <= filled ? 1 : 0.25)
                .scaleEffect(n <= filled ? 1 : 0.88)
        } else {
            GlassShape()
                .fill(Color(red: 0.2, green: 0.45, blue: 0.85))
                .mask(alignment: .bottom) {
                    Rectangle().frame(height: n <= filled ? 22 : 0)
                }
                .overlay(GlassShape().stroke(ink, lineWidth: 2))
                .frame(width: 22, height: 28)
        }
    }
}

/// One segment per unit (9–30), filled in the band's ink.
private struct SegmentBar: View {
    let filled: Int
    let total: Int
    let ink: Color

    var body: some View {
        HStack(spacing: total > 20 ? 2 : 3) {
            ForEach(0..<max(total, 1), id: \.self) { i in
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(i < filled ? ink : ink.opacity(0.18))
            }
        }
        .frame(height: 14)
        .animation(.snappy, value: filled)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(filled) of \(total)")
    }
}

/// A plain progress bar for big targets (over 30), with a tick when the goal is passed.
private struct CountBar: View {
    let value: Int
    let total: Int
    let ink: Color

    var body: some View {
        GeometryReader { geo in
            let fraction = min(1, Double(value) / Double(max(total, 1)))
            ZStack(alignment: .leading) {
                Capsule().fill(ink.opacity(0.18))
                Capsule().fill(ink).frame(width: max(value > 0 ? 10 : 0, geo.size.width * fraction))
            }
        }
        .frame(height: 12)
        .animation(.snappy, value: value)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) of \(total)")
    }
}

/// A tumbler: slightly wider at the top than the bottom.
private struct GlassShape: Shape {
    func path(in rect: CGRect) -> Path {
        let inset = rect.width * 0.12
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

#Preview {
    DayBandsScreen()
        .modelContainer(ModelContainer.previewContainer())
}
