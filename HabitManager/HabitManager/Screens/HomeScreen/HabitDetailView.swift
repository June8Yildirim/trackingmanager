//
//  HabitDetailView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Habit Detail View

struct HabitDetailView: View {
    @Bindable var habit: Habit
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingEditView = false
    @State private var showingDeleting = false
    @State private var selectedTimeframe: TimeFrame = .week
    
    enum TimeFrame: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case quarter = "Quarter"
        case year = "Year"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HabitDetailHeaderView(habit: habit)
                    
                    // Quick Actions
                    HabitQuickActionsView(habit: habit)
                    
                    // Statistics
                    HabitStatisticsView(habit: habit, timeframe: selectedTimeframe)
                    
                    // Recent Activity
                    HabitRecentActivityView(habit: habit)
                }
                .padding()
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditView = true
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Delete") {
                     showingDeleting = true
                    }
                }
            }
            .sheet(isPresented: $showingEditView) {
                EditHabitView(habit: habit)
            }
        }
        .alert("Delete Habit", isPresented: $showingDeleting) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
               
                    deleteHabit(habit)
                 
            }
        } message: {
            Text("Are you sure you want to delete this habit? This action cannot be undone.")
        }

    }
    private func deleteHabit(_ habit: Habit) {
        withAnimation {
            modelContext.delete(habit)
            try? modelContext.save()
            dismiss()
        }
    }
}

