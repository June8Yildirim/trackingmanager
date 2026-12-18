//
//  MoodScreen.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftData
import SwiftUI

#Preview {
    MoodScreen()
        .modelContainer(ModelContainer.previewContainer())
}
struct MoodScreen: View {
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.modelContext) private var modelContext
    @State private var isAddMoodVisible: Bool = false
    @State private var selectedDate: Date = Date()

    @State private var selectedMood: MoodType?
    @State private var noteText: String = ""
    @State private var showingNoteInput = false
    @State private var showingReminderSettings = false
    private var router = AppRouter.shared
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        NavigationStack {
            if isIPad {
                iPadLayout
            } else {
                iPhoneLayout
            }
        }
        .sheet(isPresented: $showingReminderSettings) {
            SettingsScreen(startAt: .reminders)
        }
        .onAppear {
            openMoodEntryIfRequested()
        }
        .onChange(of: router.isMoodEntryRequested) {
            openMoodEntryIfRequested()
        }
    }
    
    private var iPhoneLayout: some View {
        ZStack {
            Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 8) {
                    Text("How are you feeling today?")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    MonthlyMoodCalendarView(moods: moods, selectedDate: $selectedDate)
                }
            }
            .navigationTitle("Daily Mood")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingReminderSettings = true
                    } label: {
                        Image(systemName: "bell")
                    }
                    .accessibilityLabel("Reminders")
                }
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
                    noteText: $noteText
                )
            }
            .onAppear {
                loadSelectedDateMood()
            }
            .onChange(of: selectedDate) {
                loadSelectedDateMood()
            }
    }
    
    private var iPadLayout: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                // Left sidebar - Date picker and stats
                VStack(alignment: .leading, spacing: 20) {
                    Text("Daily Mood")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    Text("How are you feeling?")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    
                    // Date picker
                    DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .padding()
                        .background(Color.cardBackground(for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                        .onChange(of: selectedDate) {
                            loadSelectedDateMood()
                        }
                    
                    // Current mood display
                    if let mood = selectedMood {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Selected Date")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Text(mood.emoji)
                                    .font(.system(size: 40))
                                
                                VStack(alignment: .leading) {
                                    Text(mood.name)
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                    
                                    if !noteText.isEmpty {
                                        Text(noteText)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .lineLimit(2)
                                    }
                                }
                                
                                Spacer()
                            }
                        }
                        .identityCard(tint: mood.color)
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        selectedDate = Date()
                        loadSelectedDateMood()
                        isAddMoodVisible.toggle()
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Mood")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .frame(width: min(350, geometry.size.width * 0.35))
                .background(Color.backgroundSecondary(for: colorScheme))
                
                // Main content - Calendar
                ScrollView {
                    VStack(spacing: 20) {
                        MonthlyMoodCalendarView(moods: moods, selectedDate: $selectedDate)
                            .padding()
                    }
                }
                .frame(maxWidth: .infinity)
                .background(Color.backgroundPrimary(for: colorScheme))
                .navigationTitle("Mood Tracking")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            showingReminderSettings = true
                        } label: {
                            Image(systemName: "bell")
                        }
                        .accessibilityLabel("Reminders")
                    }
                }
            }
            .background(Color.backgroundPrimary(for: colorScheme))
        }
        .background(Color.backgroundPrimary(for: colorScheme))
        .sheet(isPresented: $isAddMoodVisible) {
            MoodSelectionSheet(
                selectedDate: selectedDate,
                selectedMood: $selectedMood,
                noteText: $noteText
            )
        }
    }
    /// Opens today's mood entry when asked to from a notification or widget.
    private func openMoodEntryIfRequested() {
        guard router.isMoodEntryRequested else { return }
        router.isMoodEntryRequested = false
        selectedDate = Date()
        loadSelectedDateMood()
        isAddMoodVisible = true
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
