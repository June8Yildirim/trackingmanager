//
//  SharedHabitDetailView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct SharedHabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    
    let habit: Habit
    @Query(sort: \Team.name, order: .forward) private var teams: [Team]
    
    @State private var showingShareSheet = false
    
    private var team: Team? {
        guard let teamId = habit.teamId else { return nil }
        return teams.first { $0.id == teamId }
    }
    
    private var participants: [SharedHabitParticipant] {
        (habit.participants ?? []).sorted { $0.joinedAt < $1.joinedAt }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Habit Header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: habit.icon)
                                .font(.system(size: 40))
                                .foregroundColor(habit.swiftUIColor)
                                .frame(width: 60, height: 60)
                                .background(habit.swiftUIColor.opacity(0.2))
                                .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(habit.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                if let team = team {
                                    HStack {
                                        Image(systemName: team.icon)
                                            .foregroundColor(team.swiftUIColor)
                                        Text(team.name)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                            
                            Spacer()
                        }
                        
                        if let description = habit.habitDescription, !description.isEmpty {
                            Text(description)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.backgroundSecondaryColor(for: colorScheme))
                    .cornerRadius(12)
                    
                    // Statistics
                    HStack(spacing: 16) {
                        StatCardView(
                            title: "Current Streak",
                            value: "\(habit.currentStreak)",
                            icon: "flame.fill",
                            color: .orange
                        )
                        
                        StatCardView(
                            title: "Longest Streak",
                            value: "\(habit.longestStreak)",
                            icon: "star.fill",
                            color: .yellow
                        )
                        
                        StatCardView(
                            title: "Total",
                            value: "\(habit.totalCompletions)",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                    
                    // Participants Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Participants")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if participants.isEmpty {
                            Text("No participants yet")
                                .foregroundColor(.secondary)
                                .padding()
                        } else {
                            ForEach(participants, id: \.id) { participant in
                                ParticipantRowView(participant: participant)
                            }
                        }
                    }
                    .padding(.vertical)
                    
                    // Share Button
                    Button(action: {
                        showingShareSheet = true
                    }) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                            Text("Invite Team Members")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(habit.swiftUIColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Shared Habit")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.backgroundPrimary(for: colorScheme))
            .sheet(isPresented: $showingShareSheet) {
                ShareHabitView(habit: habit)
            }
        }
    }
}

struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.backgroundSecondaryColor(for: colorScheme))
        .cornerRadius(12)
    }
}

struct ParticipantRowView: View {
    let participant: SharedHabitParticipant
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "person.fill")
                        .foregroundColor(.blue)
                }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(participant.userName ?? "Anonymous")
                    .font(.headline)
                
                Text(participant.role.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            VStack(alignment: .leading, spacing: 4) {
                Text("Today task is: \(participant.habit?.isCompletedToday ?? true ? "✔️" : "❌"  )")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Joined \(participant.joinedAt, style: .date)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
            }
        }
        .padding()
        .background(Color.backgroundSecondaryColor(for: colorScheme))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Habit.self,
        Team.self,
        SharedHabitParticipant.self,
        configurations: config
    )
    
    let sampleTeam = Team(name: "Fitness Team", colorHex: "#FF6B6B")
    let sampleHabit = Habit(name: "Daily Exercise", category: .fitness)
    sampleHabit.isShared = true
    sampleHabit.teamId = sampleTeam.id
    
    return SharedHabitDetailView(habit: sampleHabit)
        .modelContainer(container)
}
