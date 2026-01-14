//
//  TeamDetailView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct TeamDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    let team: Team
    @Query(sort: \Habit.name, order: .forward) private var allHabits: [Habit]
    @Query(sort: \SharedHabitParticipant.joinedAt, order: .forward) private var allParticipants: [SharedHabitParticipant]
    @Query(sort: \TeamInvitation.createdAt, order: .reverse) private var allInvitations: [TeamInvitation]
    
    @State private var showingInviteSheet = false
    @State private var showingShareSheet = false
    @State private var shareInvitation: TeamInvitation? = nil
    
    private var teamHabits: [Habit] {
        allHabits.filter { $0.teamId == team.id && $0.isShared }
    }
    
    private var participants: [SharedHabitParticipant] {
        allParticipants.filter { $0.team?.id == team.id }
    }
    
    private var activeInvitation: TeamInvitation? {
        allInvitations.first { $0.teamId == team.id && $0.isValid }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Team Header
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: team.icon)
                            .font(.system(size: 50))
                            .foregroundColor(team.swiftUIColor)
                            .frame(width: 70, height: 70)
                            .background(team.swiftUIColor.opacity(0.2))
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(team.name)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if let desc = team.desc, !desc.isEmpty {
                                Text(desc)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                    }
                }
                .padding()
                .background(Color.backgroundSecondaryColor(for: colorScheme))
                .cornerRadius(12)
                
                // Action Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        shareTeam()
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share Team")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(team.swiftUIColor.opacity(0.2))
                        .foregroundColor(team.swiftUIColor)
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        showingInviteSheet = true
                    }) {
                        HStack {
                            Image(systemName: "person.badge.plus")
                            Text("Invite Members")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(team.swiftUIColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
                
                // Statistics
                HStack(spacing: 16) {
                    TeamStatCard(
                        title: "Members",
                        value: "\(participants.count)",
                        icon: "person.2.fill",
                        color: .blue
                    )
                    
                    TeamStatCard(
                        title: "Habits",
                        value: "\(teamHabits.count)",
                        icon: "checkmark.circle.fill",
                        color: .green
                    )
                }
                .padding(.horizontal)
                
                // Participants Section
                if !participants.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Members")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ForEach(participants, id: \.id) { participant in
                            ParticipantRowView(participant: participant)
                        }
                    }
                    .padding(.vertical)
                }
                
                // Shared Habits Section
                if !teamHabits.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Shared Habits")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ForEach(teamHabits) { habit in
                            NavigationLink(destination: SharedHabitDetailView(habit: habit)) {
                                HStack {
                                    Image(systemName: habit.icon)
                                        .foregroundColor(habit.swiftUIColor)
                                    Text(habit.name)
                                        .font(.headline)
                                    Spacer()
                                }
                                .padding()
                                .background(Color.backgroundSecondaryColor(for: colorScheme))
                                .cornerRadius(8)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .padding()
        }
        .navigationTitle(team.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.backgroundPrimary(for: colorScheme))
        .sheet(isPresented: $showingInviteSheet) {
            InviteTeamMemberView(team: team)
        }
        .sheet(isPresented: $showingShareSheet) {
            if let invitation = shareInvitation {
                InvitationCodeSheet(
                    invitation: invitation,
                    team: team,
                    onShare: {
                        shareTeamInfo(invitation: invitation)
                    }
                )
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func shareTeam() {
        // Check if there's an active invitation, otherwise create one
        if let invitation = activeInvitation {
            shareInvitation = invitation
            showingShareSheet = true
        } else {
            // Create a new invitation for sharing
            createInvitationForSharing()
        }
    }
    
    private func createInvitationForSharing() {
        let code = TeamInvitation.generateInvitationCode()
        
        // Check if code already exists
        let existingCode = allInvitations.first { $0.invitationCode == code }
        guard existingCode == nil else {
            // Regenerate if duplicate (very unlikely)
            createInvitationForSharing()
            return
        }
        
        let invitation = TeamInvitation(
            invitationCode: code,
            teamId: team.id,
            invitedByUserId: nil, // TODO: Get from current user
            invitedByUserName: nil,
            expiresAt: Calendar.current.date(byAdding: .day, value: 30, to: Date()), // Expires in 30 days
            team: team
        )
        
        modelContext.insert(invitation)
        
        do {
            try modelContext.save()
            shareInvitation = invitation
            showingShareSheet = true
        } catch {
            print("Failed to create invitation: \(error)")
        }
    }
    
    private func shareTeamInfo(invitation: TeamInvitation) {
        let teamDescription = team.desc?.isEmpty == false ? "\n\(team.desc!)" : ""
        let shareText = """
        Join my team "\(team.name)" on HabitTracking!\(teamDescription)
        
        Invitation Code: \(invitation.invitationCode)
        
        Use this code in the app to join the team and start tracking habits together!
        """
        
        // Copy to clipboard as well
        UIPasteboard.general.string = shareText
    }
}

struct TeamStatCard: View {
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

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Team.self,
        Habit.self,
        SharedHabitParticipant.self,
        TeamInvitation.self,
        configurations: config
    )
    
    let sampleTeam = Team(name: "Fitness Team", colorHex: "#FF6B6B")
    
    return NavigationStack {
        TeamDetailView(team: sampleTeam)
    }
    .modelContainer(container)
}
