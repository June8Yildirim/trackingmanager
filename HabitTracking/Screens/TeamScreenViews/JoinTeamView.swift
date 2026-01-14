//
//  JoinTeamView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct JoinTeamView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    @Query(sort: \Team.name, order: .forward) private var teams: [Team]
    @Query(sort: \TeamInvitation.createdAt, order: .reverse) private var allInvitations: [TeamInvitation]
    
    @State private var invitationCode = ""
    @State private var isSearching = false
    @State private var foundInvitation: TeamInvitation? = nil
    @State private var foundTeam: Team? = nil
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var showingSuccess = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    
                    Text("Join a Team")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Enter the invitation code shared by your team")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                // Code Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Invitation Code")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter 6-digit code", text: $invitationCode)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.allCharacters)
                        .autocorrectionDisabled()
                        .monospaced()
                        .onChange(of: invitationCode) { oldValue, newValue in
                            // Auto-uppercase and limit to 6 characters
                            invitationCode = String(newValue.uppercased().prefix(6))
                            searchInvitation()
                        }
                }
                .padding(.horizontal)
                
                // Found Team Preview
                if let invitation = foundInvitation, let team = foundTeam {
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: team.icon)
                                .font(.title2)
                                .foregroundColor(team.swiftUIColor)
                                .frame(width: 50, height: 50)
                                .background(team.swiftUIColor.opacity(0.2))
                                .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(team.name)
                                    .font(.headline)
                                
                                if let desc = team.desc, !desc.isEmpty {
                                    Text(desc)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color.backgroundSecondaryColor(for: colorScheme))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                        Button(action: {
                            joinTeam(invitation: invitation, team: team)
                        }) {
                            Text("Join Team")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(team.swiftUIColor)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Error Message
                if showingError {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }
                
                Spacer()
            }
            .navigationTitle("Join Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Success!", isPresented: $showingSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                if let team = foundTeam {
                    Text("You've successfully joined \(team.name)!")
                }
            }
        }
    }
    
    private func searchInvitation() {
        guard invitationCode.count == 6 else {
            foundInvitation = nil
            foundTeam = nil
            showingError = false
            return
        }
        
        // Find invitation by code
        let invitation = allInvitations.first { $0.invitationCode == invitationCode && $0.isValid }
        
        if let invitation = invitation {
            // Find the team
            let team = teams.first { $0.id == invitation.teamId }
            
            if let team = team {
                foundInvitation = invitation
                foundTeam = team
                showingError = false
            } else {
                foundInvitation = nil
                foundTeam = nil
                showingError = true
                errorMessage = "Team not found"
            }
        } else {
            foundInvitation = nil
            foundTeam = nil
            showingError = true
            errorMessage = "Invalid or expired invitation code"
        }
    }
    
    private func joinTeam(invitation: TeamInvitation, team: Team) {
        // Check if user is already a participant
        // TODO: Get current user ID from authentication
        let currentUserId = UUID() // Placeholder - should come from auth system
        
        // Create participant
        let participant = SharedHabitParticipant(
            userId: currentUserId,
            userName: nil, // TODO: Get from current user
            userEmail: nil, // TODO: Get from current user
            role: .member,
            habit: nil,
            team: team
        )
        
        modelContext.insert(participant)
        
        // Update invitation status
        invitation.status = .accepted
        invitation.acceptedAt = Date()
        
        do {
            try modelContext.save()
            showingSuccess = true
        } catch {
            showingError = true
            errorMessage = "Failed to join team: \(error.localizedDescription)"
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Team.self,
        TeamInvitation.self,
        SharedHabitParticipant.self,
        configurations: config
    )
    
    return JoinTeamView()
        .modelContainer(container)
}
