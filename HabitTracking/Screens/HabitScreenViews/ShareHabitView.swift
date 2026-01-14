//
//  ShareHabitView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct ShareHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    let habit: Habit
    @Query(sort: \Team.name, order: .forward) private var teams: [Team]
    
    @State private var selectedTeam: Team? = nil
    @State private var isCreatingTeam = false
    @State private var newTeamName = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if teams.isEmpty {
                        Text("No teams available. Create a team first.")
                            .foregroundColor(.secondary)
                    } else {
                        Picker("Select Team", selection: $selectedTeam) {
                            Text("None").tag(Team?.none)
                            ForEach(teams, id: \.id) { team in
                                HStack {
                                    Image(systemName: team.icon)
                                        .foregroundColor(team.swiftUIColor)
                                    Text(team.name)
                                }
                                .tag(Team?.some(team))
                            }
                        }
                    }
                } header: {
                    Text("Share With Team")
                } footer: {
                    Text("When you share a habit with a team, team members can see and join the habit challenge.")
                }
                
                Section {
                    Button(action: {
                        isCreatingTeam = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Create New Team")
                        }
                    }
                }
            }
            .navigationTitle("Share Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Share") {
                        shareHabit()
                    }
                    .disabled(selectedTeam == nil)
                }
            }
            .sheet(isPresented: $isCreatingTeam) {
                createTeamSheet
            }
        }
    }
    private var createTeamSheet: some View {
        CreateTeamView(newTeamName: $newTeamName) { (name: String) in
            self.createTeam(name: name)
            self.newTeamName = "" // Clear for next time
        }
    }
    
  
    private func shareHabit() {
        guard let team = selectedTeam else { return }
        
        // Mark habit as shared
        habit.isShared = true
        habit.teamId = team.id
        habit.sharedHabitId = UUID() // Generate unique ID for this shared habit
        
        // Add current user as owner participant
        // Note: In a real implementation, you'd get the current user's ID from UserProfile
        let participant = SharedHabitParticipant(
            userId: UUID(), // Current user ID (would come from auth system)
            userName: nil,
            userEmail: nil,
            role: .owner,
            habit: habit,
            team: team
        )
        
        modelContext.insert(participant)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to share habit: \(error)")
        }
    }
    
    private func createTeam(name: String) {
        guard !name.isEmpty else { return }
        
        let team = Team(
            name: name,
            description: nil,
            colorHex: "#007AFF",
            icon: "person.3.fill"
        )
        
        modelContext.insert(team)
        
        do {
            try modelContext.save()
            selectedTeam = team
            isCreatingTeam = false
        } catch {
            print("Failed to create team: \(error)")
        }
    }
}

struct CreateTeamView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Switch to @State if this view owns the data entry
//    @State private var internalTeamName: String = ""
    @Binding var newTeamName: String // Must be Binding to update Parent's state
     let onCreate: (String) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // Use a local state for more reliable UI updates
                    TextField("Team Name", text: $newTeamName)
                        .autocorrectionDisabled()
                } header: {
                    Text("Team Information")
                }
            }
            .navigationTitle("New Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(newTeamName)
                        dismiss()
                    }
                    // Trimming prevents entering just spaces to bypass validation
                    .disabled(newTeamName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, Team.self, SharedHabitParticipant.self, configurations: config)
    
    let sampleHabit = Habit(name: "Daily Exercise", category: .fitness)
    
    return ShareHabitView(habit: sampleHabit)
        .modelContainer(container)
}
