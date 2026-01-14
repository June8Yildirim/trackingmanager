//
//  InviteTeamMemberView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData
import UIKit

struct InviteTeamMemberView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let team: Team
    
    @Query(sort: \TeamInvitation.createdAt, order: .reverse) private var fetchInvitations: [TeamInvitation]
    
    private var allInvitations:[TeamInvitation] {
        fetchInvitations.filter {$0.teamId == team.id}
    }
    
    @State private var showingInviteCodeSheet = false
    @State private var newInvitation: TeamInvitation? = nil
   
    private var activeInvitations: [TeamInvitation] {
        allInvitations.filter { $0.isValid }
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    if activeInvitations.isEmpty {
                        Text("No active invitations")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(activeInvitations) { invitation in
                            InvitationRowView(invitation: invitation)
                        }
                    }
                } header: {
                    Text("Active Invitations")
                } footer: {
                    Text("Share the invitation code with team members. They can join using the code.")
                }
                
                Section {
                    Button(action: {
                        createNewInvitation()
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Create Invitation Code")
                        }
                    }
                }
            }
            .navigationTitle("Invite Members")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingInviteCodeSheet) {
                if let invitation = newInvitation {
                    InvitationCodeSheet(
                        invitation: invitation,
                        team: team,
                        onShare: {
                            shareInvitation(invitation)
                        }
                    )
                }
            }
            .alert("Copied!", isPresented: .constant(false)) {
                Button("OK") { }
            } message: {
                Text("Invitation code copied to clipboard")
            }
        }
    }
    
    private func createNewInvitation() {
        let code = TeamInvitation.generateInvitationCode()
        
        // Check if code already exists
        let existingCode = allInvitations.first { $0.invitationCode == code }
        guard existingCode == nil else {
            // Regenerate if duplicate (very unlikely)
            createNewInvitation()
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
            newInvitation = invitation
            showingInviteCodeSheet = true
        } catch {
            print("Failed to create invitation: \(error)")
        }
    }
    
    private func shareInvitation(_ invitation: TeamInvitation) {
        let shareText = """
        Join my team "\(team.name)" on HabitTracking!
        
        Invitation Code: \(invitation.invitationCode)
        
        Use this code in the app to join the team.
        """
        
        // Use ShareLink for iOS 16+
        // For now, copy to clipboard as fallback
        UIPasteboard.general.string = shareText
    }
}

struct InvitationRowView: View {
    let invitation: TeamInvitation
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Code: \(invitation.invitationCode)")
                    .font(.headline)
                    .monospaced()
                
                Text("Created \(invitation.createdAt, style: .relative)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let expiresAt = invitation.expiresAt {
                    Text("Expires \(expiresAt, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: {
                copyToClipboard(invitation.invitationCode)
            }) {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
    }
}

struct InvitationCodeSheet: View {
    @Environment(\.dismiss) private var dismiss
    let invitation: TeamInvitation
    let team: Team
    let onShare: () -> Void
    
    private var shareText: String {
        """
        Join my team "\(team.name)" on HabitTracking!
        
        Invitation Code: \(invitation.invitationCode)
        
        Use this code in the app to join the team.
        """
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(team.swiftUIColor)
                    .padding()
                
                Text("Invitation Created!")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Share this code with your team members")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                // Invitation Code Display
                VStack(spacing: 12) {
                    Text("Invitation Code")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(invitation.invitationCode)
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding()
                
                // Share Button
                ShareLink(item: shareText) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share Code")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(team.swiftUIColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                // Copy Button
                Button(action: {
                    UIPasteboard.general.string = invitation.invitationCode
                    onShare()
                }) {
                    HStack {
                        Image(systemName: "doc.on.doc")
                        Text("Copy Code")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Invite to \(team.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
        for: Team.self,
        TeamInvitation.self,
        configurations: config
    )
    
    let sampleTeam = Team(name: "Morning Warriors", colorHex: "#FF9500", icon: "sun.max.fill")
    
    // Insert the sample team into the context
    container.mainContext.insert(sampleTeam)
    
    return InviteTeamMemberView(team: sampleTeam)
        .modelContainer(container)
}
