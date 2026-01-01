//
//  ReportView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData
import Charts

struct ReportView: View {
    @Query(sort: \Habit.createdAt, order: .reverse) private var habits: [Habit]
    @Query(sort: \Mood.moodDate, order: .reverse) private var moods: [Mood]
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var selectedPeriod: TimePeriod = .week
    @State private var selectedHabit: Habit?
    
    // Cached computed values to avoid recalculating on every render
    @State private var cachedCompletionStats: (completed: Int, total: Int) = (0, 0)
    @State private var cachedAverageMood: Double? = nil
    @State private var cacheKey: String = ""
    @State private var hasInitialized: Bool = false
    
    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }
    
    private var completionStats: (completed: Int, total: Int) {
        cachedCompletionStats
    }
    
    private var averageMood: Double? {
        cachedAverageMood
    }
    
    private func refreshCache() {
        let newCacheKey = "\(selectedPeriod.rawValue)-\(activeHabits.count)-\(moods.count)"
        guard newCacheKey != cacheKey || !hasInitialized else {
            return
        }
        
        let result = updateCachedStats(
            selectedPeriod: selectedPeriod,
            activeHabits: activeHabits,
            moods: moods
        )
        cachedCompletionStats = result.stats
        cachedAverageMood = result.averageMood
        cacheKey = result.cacheKey
        hasInitialized = true
        
        // Debug output
        #if DEBUG
        print("🔄 Cache refreshed: \(activeHabits.count) habits, \(moods.count) moods")
        print("   Stats: \(result.stats.completed)/\(result.stats.total)")
        #endif
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Period selector
                    Picker("Period", selection: $selectedPeriod) {
                        ForEach(TimePeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .onChange(of: selectedPeriod) {
                        refreshCache()
                    }
                    .onChange(of: habits) { oldValue, newValue in
                        // Refresh when habits array changes
                        if oldValue.count != newValue.count {
                            refreshCache()
                        }
                    }
                    .onChange(of: moods) { oldValue, newValue in
                        // Refresh when moods array changes
                        if oldValue.count != newValue.count {
                            refreshCache()
                        }
                    }
                    .onAppear {
                        // Always refresh on appear to ensure data is loaded
                        refreshCache()
                    }
                    .task(id: activeHabits.count) {
                        // Refresh when active habits count changes
                        refreshCache()
                    }
                    .task(id: moods.count) {
                        // Refresh when moods count changes
                        refreshCache()
                    }
                    
                    if !activeHabits.isEmpty || !moods.isEmpty {
    //                    CompletionGridView(completionStats: completionStats, averageMood: averageMood, activeHabits: activeHabits)
                        HeatmapView(selectedPeriod: selectedPeriod, activeHabits: activeHabits, colorScheme: colorScheme)
                        ChartsView(activeHabits: activeHabits, moods: moods, selectedPeriod: selectedPeriod)
                    } else {
                        // Empty state
                        VStack(spacing: 16) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.system(size: 64))
                                .foregroundColor(Color.textSecondary(for: colorScheme))
                            Text("No Data Available")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(Color.textPrimary(for: colorScheme))
                            Text("Start tracking habits to see your reports here")
                                .font(.subheadline)
                                .foregroundColor(Color.textSecondary(for: colorScheme))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 60)
                    }
                    
                   
                }
            }
            .navigationTitle("Reports")
            .background(Color.backgroundPrimary(for: colorScheme))
        }
    }
    
}


#Preview {
    ReportView()
        .modelContainer(ModelContainer.previewContainer())
}
