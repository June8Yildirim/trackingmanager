//
//  MonthlyMoodCalendarView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftData
import SwiftUI

// MARK: - SwiftUI View for Monthly Mood Calendar
struct MonthlyMoodCalendarView: View {
    let moods: [Mood]
    @State private var isShowingMoodSheet = false // New trigger
    @State private var currentMonth: Date = Date()
    @State private var selectedMood: MoodType?
    @Binding var selectedDate: Date
    @State private var noteText = ""
    @State private var hasAppeared = false

    private let calendar = Calendar.current
    var body: some View {
        // One rhythm: 12pt between month, selected day, stats and grid
        VStack(spacing: 12) {
            // Month Navigation
            HStack {
                Button(action: { currentMonth = currentMonth.previousMonth() })
                {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                }

                Text(currentMonth.monthYearString)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)

                Button(action: { currentMonth = currentMonth.nextMonth() }) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                }
            }
            .padding(.horizontal)

            // Selected Date Header with Mood Info
            VStack(spacing: 6) {
                Text(selectedDate.formatted(date: .complete, time: .omitted))
                    .font(.headline)

                if let mood = getMood(for: selectedDate) {
                    HStack(spacing: 8) {
                        Text(mood.displayEmoji)
                            .font(.title2)
                        Text(mood.displayName)
                            .font(.subheadline.weight(.medium))
                        Label(mood.moodType.weatherName, systemImage: mood.moodType.weatherSymbol)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(mood.displayColor.opacity(0.2), in: Capsule())
                    }
                }
            }
            .animation(.snappy(duration: 0.25), value: selectedDate)
        
            // Month Stats
            let stats = getMonthlyMoodStats(month: currentMonth)
            HStack {
                StatView(
                    count: stats.positive,
                    label: "Positive",
                    color: MoodInk.color(forScore: 4)
                )
                StatView(count: stats.neutral, label: "Neutral", color: MoodInk.color(forScore: 3))
                StatView(count: stats.negative, label: "Negative", color: MoodInk.color(forScore: 2))
                StatView(count: stats.total, label: "Total", color: .gray)
            }
            .padding(.horizontal)

            // Calendar Grid
            let monthlyCalendar = getMonthlyMoodCalendar(month: currentMonth)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible()), count: 7),
                spacing: 8
            ) {
                // Weekday headers
                // Indexed: "T" and "S" repeat, and duplicate IDs made two of them disappear
                ForEach(Array(["S", "M", "T", "W", "T", "F", "S"].enumerated()), id: \.offset) { _, day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }

                // Calendar days
                ForEach(monthlyCalendar) { day in
                    DayMoodCell(dailyMood: day, selectedDate: $selectedDate)
                      
                }
            }
            .padding()

            // Why: the selected day's note and what the day was about, under the calendar
            if let mood = getMood(for: selectedDate) {
                MoodReasonCard(mood: mood)
                    .padding(.horizontal)
                    .transition(.opacity)
                    .id(mood.id) // fade between days instead of morphing one note into another
            }

            // Streak Info
            let streaks = getMoodStreaks()
            HStack {
                StreakView(
                    count: streaks.current,
                    label: "Current Streak"
                )
                StreakView(
                    count: streaks.longest,
                    label: "Longest Streak"
                )
            }
            .padding()
        }
        .onAppear {
            hasAppeared = true
        }
        .onChange(of: selectedDate) {
            loadSelectedDateMood()
//            if hasAppeared {
//                    isShowingMoodSheet = true
//                }
            isShowingMoodSheet = true
        }
        .sheet(isPresented: $isShowingMoodSheet) {
            MoodSelectionSheet(
                selectedDate: selectedDate,
                selectedMood: $selectedMood,
                noteText: $noteText,
             )
        }
    }
    
    private func getMood(for date: Date) -> Mood? {
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        return moods.first { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }
    }
    
    private func getMonthlyMoodStats(month: Date) -> (positive: Int, neutral: Int, negative: Int, total: Int) {
        let monthStart = month.startOfMonth(using: calendar)
        let monthEnd = month.endOfMonth(using: calendar)
        
        let monthMoods = moods.filter { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= monthStart && moodDay <= monthEnd
        }
        
        var positive = 0
        var neutral = 0
        var negative = 0
        
        for mood in monthMoods {
            switch mood.moodType.category {
            case .positive:
                positive += 1
            case .neutral:
                neutral += 1
            case .negative:
                negative += 1
            }
        }
        
        return (positive, neutral, negative, monthMoods.count)
    }
    
    private func getMonthlyMoodCalendar(month: Date) -> [DailyMoodCalendar] {
        let monthStart = month.startOfMonth(using: calendar)
        
        // Get the first day of the week for the month start
        let firstDayOfMonth = calendar.component(.weekday, from: monthStart)
        let daysToSubtract = (firstDayOfMonth + 5) % 7 // Adjust for Sunday = 1
        
        guard let calendarStart = calendar.date(byAdding: .day, value: -daysToSubtract, to: monthStart) else {
            return []
        }
        
        // Calculate total days to show (usually 35 or 42 days for a full calendar grid)
        let daysInMonth = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let totalDays = ((daysInMonth + daysToSubtract + 6) / 7) * 7
        
        var calendarDays: [DailyMoodCalendar] = []
        
        for dayOffset in 0..<totalDays {
            if let currentDate = calendar.date(byAdding: .day, value: dayOffset, to: calendarStart) {
                let mood = getMood(for: currentDate)
                calendarDays.append(DailyMoodCalendar(date: currentDate, mood: mood, calendar: calendar))
            }
        }
        
        return calendarDays
    }
    
    private func getMoodStreaks() -> (current: Int, longest: Int) {
        guard !moods.isEmpty else {
            return (0, 0)
        }
        
        let sortedMoods = moods.sorted { $0.moodDate > $1.moodDate }
        
        // Calculate current streak
        var currentStreak = 0
        let today = calendar.startOfDay(for: Date())
        var checkDate = today
        
        for mood in sortedMoods {
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            if calendar.isDate(moodDay, inSameDayAs: checkDate) {
                currentStreak += 1
                if let previousDay = calendar.date(byAdding: .day, value: -1, to: checkDate) {
                    checkDate = previousDay
                } else {
                    break
                }
            } else if moodDay < checkDate {
                // Gap found, streak ends
                break
            }
        }
        
        // Calculate longest streak
        var longestStreak = 0
        var tempStreak = 0
        var previousDate: Date?
        
        for mood in sortedMoods.sorted(by: { $0.moodDate < $1.moodDate }) {
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            
            if let prev = previousDate {
                let daysBetween = calendar.dateComponents([.day], from: prev, to: moodDay).day ?? 0
                if daysBetween == 1 {
                    tempStreak += 1
                } else {
                    longestStreak = max(longestStreak, tempStreak)
                    tempStreak = 1
                }
            } else {
                tempStreak = 1
            }
            previousDate = moodDay
        }
        
        longestStreak = max(longestStreak, tempStreak)
        
        return (currentStreak, longestStreak)
    }
    
    private func loadSelectedDateMood() {
        if let mood = getMood(for: selectedDate) {
            selectedMood = mood.moodType
            noteText = mood.note ?? ""
        } else {
            selectedMood = nil
            noteText = ""
        }
    }

}

// MARK: - Mood reason

/// The reason behind a day's mood: its note, set like a journal entry, and its tags.
private struct MoodReasonCard: View {
    let mood: Mood
    @Environment(\.colorScheme) private var colorScheme

    private var note: String? {
        let text = (mood.note ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let note {
                Text("\u{201C}\(note)\u{201D}")
                    .font(.system(.body, design: .serif))
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }

            if !mood.tags.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("What the day was about")
                        .font(.caption)
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                    FlowTags(tags: mood.tags, tint: mood.displayColor)
                }
            }

            if note == nil && mood.tags.isEmpty {
                Label("No note for this day. Tap the day to add one.", systemImage: "square.and.pencil")
                    .font(.footnote)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .identityCard(tint: mood.displayColor)
        .accessibilityElement(children: .combine)
    }
}

/// Tag chips that wrap onto new lines.
private struct FlowTags: View {
    let tags: [MoodTag]
    let tint: Color

    var body: some View {
        WrapLayout(spacing: 6) {
            ForEach(tags) { tag in
                Label(tag.name, systemImage: tag.icon)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(tint.opacity(0.18), in: Capsule())
            }
        }
    }
}

/// A simple left-to-right layout that wraps to the next line when a row is full.
private struct WrapLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: min(widest, maxWidth), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
