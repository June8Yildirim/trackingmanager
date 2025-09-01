import SwiftData
//
//  MonthlyMoodCalendarView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//
import SwiftUI

// MARK: - SwiftUI View for Monthly Mood Calendar
struct MonthlyMoodCalendarView: View {
    @Environment(MoodTracker.self) private var moodTracker
    @State private var currentMonth: Date = Date()
    @State private var selectedMood: MoodType?
    @Binding var selectedDate: Date
    @State private var showingMoodSelection = false
    @State private var showingNoteInput = false
    @State private var noteText = ""
    var body: some View {
        VStack {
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
            .padding()

            // Selected Date Header with Mood Info
            VStack {
                Text(selectedDate.formatted(date: .complete, time: .omitted))
                    .font(.headline)

                if let mood = moodTracker.getMood(for: selectedDate) {
                    HStack {
                        Text(mood.moodType.emoji)
                            .font(.title2)
                        Text(mood.moodType.rawValue.capitalized)
                            .font(.subheadline)
                            .foregroundColor(mood.moodType.color)
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.top)
        
            // Month Stats
            let stats = moodTracker.getMonthlyMoodStats(month: currentMonth)
            HStack {
                StatView(
                    count: stats.positive,
                    label: "Positive",
                    color: .green
                )
                StatView(count: stats.neutral, label: "Neutral", color: .blue)
                StatView(count: stats.negative, label: "Negative", color: .red)
                StatView(count: stats.total, label: "Total", color: .gray)
            }
            .padding(.horizontal)

            // Calendar Grid
            let monthlyCalendar = moodTracker.getMonthlyMoodCalendar(
                month: currentMonth
            )
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible()), count: 7),
                spacing: 8
            ) {
                // Weekday headers
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) {
                    day in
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

            // Streak Info
            let streaks = moodTracker.getMoodStreaks()
            HStack {
                StreakView(
                    count: streaks.currentStreak,
                    label: "Current Streak"
                )
                StreakView(
                    count: streaks.longestStreak,
                    label: "Longest Streak"
                )
            }
            .padding()
        }
        .sheet(isPresented: $showingMoodSelection) {
            MoodSelectionSheet(
                selectedDate: selectedDate,
                selectedMood: $selectedMood,
                noteText: $noteText,
                showingNoteInput: $showingNoteInput,
                showingMoodSelection: $showingMoodSelection
            )
            .environment(moodTracker)
        }
        .sheet(isPresented: $showingNoteInput) {
            NoteInputSheet(
                selectedDate: selectedDate,
                selectedMood: $selectedMood,
                noteText: $noteText,
                showingNoteInput: $showingNoteInput
            )
            .environment(moodTracker)
        }
        .onAppear {
            loadSelectedDateMood()
        }
        .onChange(of: selectedDate) {
            loadSelectedDateMood()
            showingMoodSelection.toggle()
        }

    }
    private func loadSelectedDateMood() {
        let calendar = Calendar.current
        if let entry = moodTracker.moods.first(where: {
            calendar.isDate($0.moodDate, inSameDayAs: selectedDate)
        }) {
            selectedMood = entry.moodType
            noteText = entry.note ?? ""
        } else {
            selectedMood = nil
            noteText = ""
        }
    }

}
