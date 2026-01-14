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
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DailyHabitsScreen()
                .tabItem {
                    Label("Home", systemImage: selectedTab == 0 ? "checkmark.circle.fill" : "house.circle")
                }
                .tag(0)
            
        AllHabitScreen()
            .tabItem {
                Label("Habits", systemImage: selectedTab == 1 ? "square.and.pencil.circle" : "scribble.variable")
            }
            .tag(1)
            
            MoodScreen()
                .tabItem {
                    Label("Mood", systemImage: selectedTab == 2 ? "heart.badge.bolt" : "thermometer.variable.and.figure")
                }
                .tag(2)
            
            ReportScreen()
                .tabItem {
                    Label("Reports", systemImage: selectedTab == 3 ? "chart.line.uptrend.xyaxis" : "chart.bar")
                }
                .tag(3)
            
            TeamScreen()
                .tabItem {
                    Label("Team", systemImage: selectedTab == 4 ? "dpad" : "circle.circle.fill")
                }
                .tag(4)
        }
        .background(Color.backgroundTransparent(for: colorScheme))
        .tint(Color.accent)
    }
}

#Preview {
    MainTabView()
        .modelContainer(ModelContainer.previewContainer())
}

