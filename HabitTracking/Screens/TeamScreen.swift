////
////  TeamScreen.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
//import SwiftUI
//import SwiftData
//

import SwiftUI
import SwiftData

struct TeamScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Team.name, order: .forward) private var teams: [Team]
    @Query(sort: \Habit.name, order: .forward) private var allHabits: [Habit]
    
    @State private var newTeamName = ""
    @State private var showingCreateTeam = false
    @State private var showingJoinTeam = false
    @State private var selectedTeamForInvite: Team? = nil
    
    private var sharedHabits: [Habit] {
        allHabits.filter { $0.isShared }
    }
    
    var body: some View {
        NavigationStack {
            List {
                teamListSection
                
                if !sharedHabits.isEmpty {
                    sharedHabitsSection
                }
            }
            .navigationTitle("Teams")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        showingJoinTeam = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                            .font(.title3)
                    }
                    
                    Button {
                        showingCreateTeam = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingCreateTeam) {
                createTeamSheet
            }
            .sheet(isPresented: $showingJoinTeam) {
                JoinTeamView()
            }
            .sheet(item: $selectedTeamForInvite) { team in
                InviteTeamMemberView(team: team)
            }
        }
    }
    
    // MARK: - Subviews to help Compiler Type-Checking
    
    private var teamListSection: some View {
        Section {
            ForEach(teams) { team in
                NavigationLink(destination: TeamDetailView(team: team)) {
                    TeamRowView(team: team, sharedHabits: sharedHabits.filter { $0.teamId == team.id })
                }
            }
            .onDelete(perform: deleteTeams)
        } header: {
            Text("Teams")
        } footer: {
            if teams.isEmpty {
                Text("Create teams to share habits and track progress together.")
            }
        }
    }
    
    private var sharedHabitsSection: some View {
        Section {
            ForEach(sharedHabits) { habit in
                NavigationLink(destination: SharedHabitDetailView(habit: habit)) {
                    SharedHabitRow(habit: habit, teams: teams)
                }
            }
        } header: {
            Text("Shared Habits")
        }
    }
    
    private var createTeamSheet: some View {
        CreateTeamView(newTeamName: $newTeamName) { (name: String) in
            self.createTeam(name: name)
            self.newTeamName = "" // Clear for next time
        }
    }
    
    // MARK: - Logic
    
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
             showingCreateTeam = false
        } catch {
            print("Failed to create team: \(error)")
        }
    }
    
    private func deleteTeams(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(teams[index])
            }
        }
    }
}

// Separate row for Shared Habits to keep the main body simple
struct SharedHabitRow: View {
    let habit: Habit
    let teams: [Team]
    
    var body: some View {
        HStack {
            Image(systemName: habit.icon)
                .foregroundColor(habit.swiftUIColor)
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.headline)
                if let teamId = habit.teamId,
                   let team = teams.first(where: { $0.id == teamId }) {
                    Text(team.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            Image(systemName: "person.3.fill")
                .foregroundColor(.secondary)
        }
    }
}

struct TeamRowView: View {
    let team: Team
    let sharedHabits: [Habit]
    
    var body: some View {
        HStack {
            Image(systemName: team.icon)
                .foregroundColor(team.swiftUIColor)
                .frame(width: 30, height: 30)
                .background(team.swiftUIColor.opacity(0.2))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(team.name)
                    .font(.headline)
                Text(sharedHabits.isEmpty ? "No shared habits" : "\(sharedHabits.count) shared habit\(sharedHabits.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}


//struct TeamScreen: View {
//    @Environment(\.modelContext) private var modelContext
//    @Environment(\.colorScheme) private var colorScheme
//    @Query(sort: \Team.name, order: .forward) private var teams: [Team]
//    @Query(sort: \Habit.name, order: .forward) private var allHabits: [Habit]
//    
//    @State private var newTeamName = "" // Add this
//    @State private var showingCreateTeam = false
//    @State private var selectedTeam: Team? = nil
//    
//    private var sharedHabits: [Habit] {
//        allHabits.filter { $0.isShared }
//    }
//    
//    var body: some View {
//        NavigationStack {
//            List {
//                Section {
//                    ForEach(teams) { team in
//                        TeamRowView(team: team, sharedHabits: sharedHabits.filter { $0.teamId == team.id })
//                    }
//                    .onDelete(perform: deleteTeams)
//                } header: {
//                    Text("Teams")
//                } footer: {
//                    if teams.isEmpty {
//                        Text("Create teams to share habits and track progress together.")
//                    }
//                }
//                
//                if !sharedHabits.isEmpty {
//                    Section {
//                        ForEach(sharedHabits) { habit in
//                            NavigationView(destination: SharedHabitDetailView(habit: habit)) {
//                                HStack {
//                                    Image(systemName: habit.icon)
//                                        .foregroundColor(habit.swiftUIColor)
//                                    VStack(alignment: .leading, spacing: 4) {
//                                        Text(habit.name)
//                                            .font(.headline)
//                                        if let teamId = habit.teamId,
//                                           let team = teams.first(where: { $0.id == teamId }) {
//                                            Text(team.name)
//                                                .font(.caption)
//                                                .foregroundColor(.secondary)
//                                        }
//                                    }
//                                    Spacer()
//                                    Image(systemName: "person.3.fill")
//                                        .foregroundColor(.secondary)
//                                }
//                            }
//                        }
//                    } header: {
//                        Text("Shared Habits")
//                    }
//                }
//            }
//            .navigationTitle("Teams")
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button(action: {
//                        showingCreateTeam = true
//                    }) {
//                        Image(systemName: "plus.circle.fill")
//                            .font(.title2)
//                    }
//                }
//            }
//            .sheet(isPresented: $showingCreateTeam) {
//                createTeamSheet
//            }
//        }
//    }
//    // 1. Extract the sheet logic into its own property to fix the compiler error
//    private var createTeamSheet: some View {
//        CreateTeamView(teamName: $newTeamName) { (name: String) in
//            self.createTeam(name: name)
//            self.newTeamName = "" // Reset the text field for next time
//        }
//    }
//
//    // 2. Extract the Shared Habit row to simplify the main body
//    private func habitRow(_ habit: Habit) -> some View {
//        NavigationLink(destination: SharedHabitDetailView(habit: habit)) {
//            HStack {
//                Image(systemName: habit.icon)
//                    .foregroundColor(habit.swiftUIColor)
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(habit.name)
//                        .font(.headline)
//                    
//                    // Moved the lookup logic here to help the compiler
//                    if let teamId = habit.teamId,
//                       let team = teams.first(where: { $0.id == teamId }) {
//                        Text(team.name)
//                            .font(.caption)
//                            .foregroundColor(.secondary)
//                    }
//                }
//                Spacer()
//                Image(systemName: "person.3.fill")
//                    .foregroundColor(.secondary)
//            }
//        }
//    }
//    private func createTeam(name: String) {
//        guard !name.isEmpty else { return }
//        
//        let team = Team(
//            name: name,
//            description: nil,
//            colorHex: "#007AFF",
//            icon: "person.3.fill"
//        )
//        
//        modelContext.insert(team)
//        
//        do {
//            try modelContext.save()
//        } catch {
//            print("Failed to create team: \(error)")
//        }
//    }
//    
//    private func deleteTeams(offsets: IndexSet) {
//        withAnimation {
//            for index in offsets {
//                modelContext.delete(teams[index])
//            }
//        }
//    }
//}
//
////struct TeamRowView: View {
////    let team: Team
////    let sharedHabits: [Habit]
////    @Environment(\.colorScheme) private var colorScheme
////    
////    var body: some View {
////        HStack {
////            Image(systemName: team.icon)
////                .foregroundColor(team.swiftUIColor)
////                .frame(width: 30, height: 30)
////                .background(team.swiftUIColor.opacity(0.2))
////                .clipShape(Circle())
////            
////            VStack(alignment: .leading, spacing: 4) {
////                Text(team.name)
////                    .font(.headline)
////                if !sharedHabits.isEmpty {
////                    Text("\(sharedHabits.count) shared habit\(sharedHabits.count == 1 ? "" : "s")")
////                        .font(.caption)
////                        .foregroundColor(.secondary)
////                } else {
////                    Text("No shared habits")
////                        .font(.caption)
////                        .foregroundColor(.secondary)
////                }
////            }
////            
////            Spacer()
////        }
////        .padding(.vertical, 4)
////    }
////}
//
//#Preview {
//    TeamScreen()
//        .modelContainer(ModelContainer.previewContainer())
//}
