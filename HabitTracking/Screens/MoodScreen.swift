//
//  MoodScreen.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftData
import SwiftUI

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: EmojiItem.self,
        Mood.self,
        Habit.self,
        configurations: config
    )
    MoodScreen()
        .modelContainer(container)
}
struct MoodScreen: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.modelContext) private var modelContext
    @State private var isAddMoodVisible: Bool = false
    @State private var selectedDate: Date = Date()

    @State private var selectedMood: MoodType?
    @State private var noteText: String = ""
    @State private var showingNoteInput = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
                ScrollView {
                    VStack {
                        Text("How are you feeling today?")
                            .font(.title2)
                            .padding()
                        MonthlyMoodCalendarView(moods: moods, selectedDate: $selectedDate)
                    }
                }
                .navigationTitle("Daily Mood")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            selectedDate = Date()
                            loadSelectedDateMood()
                            isAddMoodVisible.toggle()
                        }) {
                            Image(systemName: "plus.square")
                        }
                    }
                }
            }
            .sheet(isPresented: $isAddMoodVisible) {
                MoodSelectionSheet(
                    selectedDate: selectedDate,
                    selectedMood: $selectedMood,
                    noteText: $noteText,
                    showingNoteInput: $showingNoteInput,
                    showingMoodSelection: $isAddMoodVisible
                )
            }
            .sheet(isPresented: $showingNoteInput) {
                NoteInputSheet(
                    selectedDate: selectedDate,
                    selectedMood: $selectedMood,
                    noteText: $noteText,
                    showingNoteInput: $showingNoteInput
                )
            }
            .onAppear {
                loadSelectedDateMood()
            }
            .onChange(of: selectedDate) {
                loadSelectedDateMood()
            }
        }
    }
    
    private func loadSelectedDateMood() {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: selectedDate)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
        
        if let mood = moods.first(where: { mood in
            let moodDay = calendar.startOfDay(for: mood.moodDate)
            return moodDay >= dayStart && moodDay < dayEnd
        }) {
            selectedMood = mood.moodType
            noteText = mood.note ?? ""
        } else {
            selectedMood = nil
            noteText = ""
        }
    }

}

enum MoodCategory: String {
    case positive = "Positive"
    case neutral = "Neutral"
    case negative = "Negative"
}

