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
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var navigationPath = NavigationPath()
    @State private var isMenuOpen = false
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        ZStack {
            // TabView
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
                
//                SleepScreen()
//                    .tabItem {
//                        Label("Sleep", systemImage: selectedTab == 4 ? "moon.zzz.fill" : "moon.zzz")
//                    }
//                    .tag(4)
//                
//                TeamScreen()
//                    .tabItem {
//                        Label("Team", systemImage: selectedTab == 5 ? "dpad" : "circle.circle.fill")
//                    }
//                    .tag(5)
            }
            .background(Color.backgroundTransparent(for: colorScheme))
            .tint(Color.accent)
            .zIndex(0)
            .tabViewStyle(isIPad ? .automatic : .automatic)
            
//            // Floating Hamburger Button (Always on top)
//            VStack {
//                HStack {
//                    HamburgerFloatingButton(isOpen: $isMenuOpen)
//                        .padding(.top, 60) // Adjust based on your safe area
//                        .padding(.leading, 20)
//                    Spacer()
//                }
//                Spacer()
//            }
//            .zIndex(1)
//            
//            // Side Menu
//            SideMenuView(isOpen: $isMenuOpen, selectedTab: $selectedTab)
//                .zIndex(2)
        }
        .edgesIgnoringSafeArea(.all)
    }
}

// MARK: - Floating Hamburger Button
struct HamburgerFloatingButton: View {
    @Binding var isOpen: Bool
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                isOpen.toggle()
            }
        }) {
            Circle()
                .fill(Color.accent)
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: isOpen ? "xmark" : "line.horizontal.3")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
}

struct SideMenuView: View {
    @Binding var isOpen: Bool
    @Binding var selectedTab: Int
//    @Binding var navigationPath: NavigationPath
    @Environment(\.colorScheme) private var colorScheme
    @Query(sort: \Team.name, order: .forward) private var teams: [Team]
    @Query(sort: \Habit.createdAt, order: .forward) private var habits: [Habit]

    var today = Date()
    private var todayHabitsCount: Int {
        habits.filter { habit in
            if habit.frequency == .daily {
                return habit.isScheduledForDate(today)
            }
            return false
        }.count
    }
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Overlay Background
            if isOpen {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            isOpen = false
                        }
                    }
                    .transition(.opacity)
            }
            
            // Menu Content
            if isOpen {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Circle()
                                .fill(Color.accent)
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Text("U")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("John Doe")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                
                                Text("Premium Member")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Divider()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 80)
                    .padding(.bottom, 30)
                    
                    // Menu Items
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            SideMenuItem(
                                icon: "house.fill",
                                title: "Daily Habits",
                                isSelected: selectedTab == 0,
                                badgeCount: todayHabitsCount,
                                action: {
                                    selectedTab = 0
                                    isOpen = false
                                }
                            )
                            
                            SideMenuItem(
                                icon: "checklist",
                                title: "All Habits",
                                isSelected: selectedTab == 1,
                                badgeCount: habits.count,
                                action: {
                                    selectedTab = 1
                                    isOpen = false
                                }
                            )
                                                    
                            
                            SideMenuItem(
                                icon: "person.3.fill",
                                title: "Team",
                                isSelected: selectedTab == 4,
                                badgeCount: teams.count,
                                action: {
                                    selectedTab = 4
                                    isOpen = false
                                }
                            )
                            
                            Divider()
                                .padding(.vertical, 20)
                            
                            SideMenuItem(
                                icon: "gear",
                                title: "Settings",
                                action: {
                                    isOpen = false
                                    // Handle settings
                                }
                            )
                            
                            SideMenuItem(
                                icon: "questionmark.circle.fill",
                                title: "V1.1",
                                action: {
                                    isOpen = false
                                    // Handle help
                                }
                            )
                        }
                    }
                    
                    Spacer()
                    
                    // Logout Button
                    Divider()
                    
//                    Button(action: {
//                        // Handle logout
//                        isOpen = false
//                    }) {
//                        HStack {
//                            Image(systemName: "rectangle.portrait.and.arrow.right")
//                            
//                            Text("Sign Out")
//                            
//                            Spacer()
//                        }
//                        .foregroundColor(.red)
//                        .padding(.horizontal, 24)
//                        .padding(.vertical, 16)
//                    }
                }
                .frame(width: 280)
                .background(Color.backgroundPrimary(for: colorScheme))
                .offset(x: isOpen ? 0 : -280)
                .transition(.move(edge: .leading))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isOpen)
    }
}

struct SideMenuItem: View {
    let icon: String
    let title: String
    var isSelected: Bool = false
    var badgeCount: Int = 0
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .frame(width: 30)
                    .foregroundColor(isSelected ? .accent : .primary)
                
                Text(title)
                    .foregroundColor(isSelected ? .accent : .primary)
                
                Spacer()
                
                if badgeCount > 0 {
                    Text("\(badgeCount)")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .clipShape(Capsule())
                }
                
                if isSelected {
                    Circle()
                        .fill(Color.accent)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(isSelected ? Color.accent.opacity(0.1) : Color.clear)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    MainTabView()
        .modelContainer(ModelContainer.previewContainer())
}
