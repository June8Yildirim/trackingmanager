//
//  MainTabView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HabitListView()
                .tabItem {
                    Label("Habits", systemImage: selectedTab == 0 ? "checkmark.circle.fill" : "checkmark.circle")
                }
                .tag(0)
            
            MoodTrackingView()
                .tabItem {
                    Label("Mood", systemImage: selectedTab == 1 ? "heart.fill" : "heart")
                }
                .tag(1)
            
            ReportView()
                .tabItem {
                    Label("Reports", systemImage: selectedTab == 2 ? "chart.bar.fill" : "chart.bar")
                }
                .tag(2)
        }
        .tint(.blue) // Set accent color for selected tab
    }
}

#Preview {
    MainTabView()
        .modelContainer(ModelContainer.previewContainer())
}

