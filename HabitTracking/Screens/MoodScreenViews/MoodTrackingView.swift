// //
// //  MoodTrackingView.swift
// //  HabitTracking
// //
// //  Created by Cuneyt Yildirim on 2025-12-31.
// //

// import SwiftUI
// import SwiftData

// struct MoodTrackingView: View {
//     @Environment(\.modelContext) private var modelContext
//     @Environment(\.colorScheme) private var colorScheme

//     @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
//     @State private var showingAddMood = false
//     @State private var selectedDate = Date()
//     @State private var selectedMood: MoodType = .neutral
//     @State private var moodNote = ""
    
//     private var todayMood: Mood? {
//         let calendar = Calendar.current
//         let today = calendar.startOfDay(for: Date())
//         let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        
//         return moods.first { mood in
//             mood.moodDate >= today && mood.moodDate < tomorrow
//         }
//     }
    
//     var body: some View {
//         NavigationStack {
//             ScrollView {
//                 VStack(spacing: 24) {
//                     // Today's mood section
//                     VStack(spacing: 16) {
//                         Text("How are you feeling today?")
//                             .font(.title2)
//                             .fontWeight(.semibold)
//                             .padding(.top)
                        
//                         if let mood = todayMood {
//                             // Show today's mood
//                             VStack(spacing: 12) {
//                                 Text(mood.moodType.emoji)
//                                     .font(.system(size: 60))
                                
//                                 Text(mood.moodType.displayName)
//                                     .font(.title3)
//                                     .fontWeight(.medium)
                                
//                                 if let note = mood.note, !note.isEmpty {
//                                     Text(note)
//                                         .font(.body)
//                                         .foregroundColor(Color.textSecondary(for: colorScheme))
//                                         .padding()
//                                         .frame(maxWidth: .infinity)
//                                         .background(Color.backgroundPrimary(for: colorScheme))
//                                         .cornerRadius(12)
//                                 }
                                
//                                 Button("Update Mood") {
//                                     selectedMood = mood.moodType
//                                     moodNote = mood.note ?? ""
//                                     showingAddMood = true
//                                 }
//                                 .buttonStyle(.borderedProminent)
//                             }
//                             .padding()
//                             .frame(maxWidth: .infinity)
//                             .background(Color.backgroundPrimary(for: colorScheme))
//                             .cornerRadius(16)
//                             .shadow(color: Color.shadow(for: colorScheme), radius: 10, x: 0, y: 5)
//                             .padding(.horizontal)
//                         } else {
//                             // Mood selector
//                             HStack(spacing: 20) {
//                                 ForEach(MoodType.allCases, id: \.self) { moodType in
//                                     MoodButton(
//                                         moodType: moodType,
//                                         isSelected: selectedMood == moodType
//                                     ) {
//                                         selectedMood = moodType
//                                         saveMood()
//                                     }
//                                 }
//                             }
//                             .padding()
//                         }
//                     }
                    
//                     // Recent moods
//                     if !moods.isEmpty {
//                         VStack(alignment: .leading, spacing: 16) {
//                             Text("Recent Moods")
//                                 .font(.title2)
//                                 .fontWeight(.semibold)
//                                 .padding(.horizontal)
                            
//                             LazyVStack(spacing: 12) {
//                                 ForEach(Array(moods.prefix(30)), id: \.id) { mood in
//                                     MoodHistoryRow(mood: mood)
//                                 }
//                             }
//                             .padding(.horizontal)
//                         }
//                     }
//                 }
//                 .padding(.vertical)
//             }
//             .navigationTitle("Mood Tracker")
//             .background(Color.backgroundPrimary(for: colorScheme))
//             .toolbar {
//                 ToolbarItem(placement: .navigationBarTrailing) {
//                     Button(action: {
//                         if let mood = todayMood {
//                             selectedMood = mood.moodType
//                             moodNote = mood.note ?? ""
//                         }
//                         showingAddMood = true
//                     }) {
//                         Image(systemName: "plus.circle.fill")
//                             .font(.title2)
//                     }
//                 }
//             }
//             .sheet(isPresented: $showingAddMood) {
//                 AddMoodView(
//                     mood: todayMood,
//                     selectedMood: $selectedMood,
//                     moodNote: $moodNote
//                 )
//             }
//         }
//     }
    
//     private func saveMood() {
//         let calendar = Calendar.current
//         let today = calendar.startOfDay(for: Date())
        
//         // Remove existing mood for today if any
//         if let existingMood = todayMood {
//             modelContext.delete(existingMood)
//         }
        
//         let mood = Mood(
//             date: Date(),
//             moodType: selectedMood,
//             note: nil
//         )
//         modelContext.insert(mood)
        
//         do {
//             try modelContext.save()
//         } catch {
//             print("Failed to save mood: \(error)")
//         }
//     }
// }

// struct MoodButton: View {
    
//     @Environment(\.colorScheme) private var colorScheme
//     let moodType: MoodType
//     let isSelected: Bool
//     let action: () -> Void
    
//     var body: some View {
//         Button(action: action) {
//             VStack(spacing: 8) {
//                 Text(moodType.emoji)
//                     .font(.system(size: 40))
                
//                 Text(moodType.displayName)
//                     .font(.caption)
//                     .foregroundColor(Color.textPrimary(for: colorScheme))
//             }
//             .frame(width: 70, height: 90)
//             .background(isSelected ? moodType.color.opacity(0.3) : Color.gray.opacity(0.1))
//             .cornerRadius(16)
//             .overlay(
//                 RoundedRectangle(cornerRadius: 16)
//                     .stroke(isSelected ? moodType.color : Color.clear, lineWidth: 2)
//             )
//         }
//         .buttonStyle(PlainButtonStyle())
//     }
// }

// struct MoodHistoryRow: View {
//     let mood: Mood
//     @Environment(\.modelContext) private var modelContext
//     @Environment(\.colorScheme) private var colorScheme
    
//     private var dateFormatter: DateFormatter {
//         let formatter = DateFormatter()
//         formatter.dateStyle = .medium
//         formatter.timeStyle = .short
//         return formatter
//     }
    
//     var body: some View {
//         HStack(spacing: 16) {
//             Text(mood.moodType.emoji)
//                 .font(.system(size: 30))
            
//             VStack(alignment: .leading, spacing: 4) {
//                 Text(mood.moodType.displayName)
//                     .font(.headline)
                
//                 Text(dateFormatter.string(from: mood.moodDate))
//                     .font(.caption)
//                     .foregroundColor(Color.textSecondary(for:colorScheme))
                
//                 if let note = mood.note, !note.isEmpty {
//                     Text(note)
//                         .font(.caption)
//                         .foregroundColor(Color.textSecondary(for: colorScheme))
//                         .lineLimit(2)
//                 }
//             }
            
//             Spacer()
//         }
//         .padding()
//         .frame(maxWidth: .infinity, alignment: .leading)
//         .background(Color.backgroundPrimary(for: colorScheme))
//         .cornerRadius(12)
//         .shadow(color: Color.shadow(for: colorScheme), radius: 5, x: 0, y: 2)
//     }
// }

// struct AddMoodView: View {
//     @Environment(\.modelContext) private var modelContext
//     @Environment(\.dismiss) private var dismiss
//     @Environment(\.colorScheme) private var colorScheme
    
//     let mood: Mood?
//     @Binding var selectedMood: MoodType
//     @Binding var moodNote: String
    
//     var body: some View {
//         NavigationStack {
//             Form {
//                 Section("Select Mood") {
//                     Picker("Mood", selection: $selectedMood) {
//                         ForEach(MoodType.allCases, id: \.self) { moodType in
//                             HStack {
//                                 Text(moodType.emoji)
//                                 Text(moodType.displayName)
//                             }
//                             .tag(moodType)
//                         }
//                     }
//                     .pickerStyle(.menu)
//                 }
                
//                 Section("Note (Optional)") {
//                     TextEditor(text: $moodNote)
//                         .frame(height: 100)
//                 }
//             }
//             .navigationTitle(mood == nil ? "Add Mood" : "Update Mood")
//             .navigationBarTitleDisplayMode(.inline)
//             .toolbar {
//                 ToolbarItem(placement: .cancellationAction) {
//                     Button("Cancel") {
//                         dismiss()
//                     }
//                 }
//                 ToolbarItem(placement: .confirmationAction) {
//                     Button("Save") {
//                         saveMood()
//                     }
//                 }
//             }
//         }
//     }
    
//     private func saveMood() {
//         let calendar = Calendar.current
//         let today = calendar.startOfDay(for: Date())
        
//         // Remove existing mood for today if any
//         if let existingMood = mood {
//             modelContext.delete(existingMood)
//         }
        
//         let newMood = Mood(
//             date: Date(),
//             moodType: selectedMood,
//             note: moodNote.isEmpty ? nil : moodNote
//         )
//         modelContext.insert(newMood)
        
//         do {
//             try modelContext.save()
//             dismiss()
//         } catch {
//             print("Failed to save mood: \(error)")
//         }
//     }
// }

// #Preview {
//     MoodTrackingView()
//         .modelContainer(ModelContainer.previewContainer())
// }

