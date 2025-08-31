//
//  TapBarView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-24.
//

 

import SwiftUI
import SwiftData

struct TapBarView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(Toaster.self) private var toaster
//    @Environment(AuthManager.self) private var user
    
    @State private var isVisibleAddView: Bool = false
    let isAuthenticated = true
    @State private var selectedTab: TabBarItem = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
            // Main Content
            VStack {
                Spacer()
                Group {
                    if isAuthenticated {// user.isAuthenticated {
                        authenticatedContent
                    } else {
                        unauthenticatedContent
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            if toaster.isToasterVisible {
                VStack {
                    ToastNotification(
                        header: toaster.header,
                        message: toaster.message,
                        type: toaster.type
                    )
                    
                    
                    Spacer()
                }
                .zIndex(1000)
            }
            
            //             Tab Bar
            if isAuthenticated{// user.isAuthenticated {
                authenticatedTabBar
//
            } else {
                unauthenticatedTabBar

            }
            
            HStack {
                Spacer()
                Button(action: {
                    isVisibleAddView.toggle()
                }) {
                    Image(systemName: "plus")
                }
                .padding()
                .buttonStyle(.plain)
                .background(
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .stroke(Color.blue, lineWidth: 2)

                )
            }
            
            .padding(.vertical, 84)
        }
        .fullScreenCover(isPresented: $isVisibleAddView) {
            AddHabitView()
        }
//        .onChange(of: user.isAuthenticated) {
//            selectedTab = user.isAuthenticated ? .today : .signin
//        }
        
       
        .ignoresSafeArea(edges: .bottom)
    }
    @ViewBuilder
    private var authenticatedContent: some View {
        switch selectedTab {
        case .home: HomeScreen()
        case .report: ReportView()
        case .mood: MoodView()
        case .profile: ProfileView()
        default: HomeScreen()
        }
    }

    @ViewBuilder
    private var unauthenticatedContent: some View {

        switch selectedTab {
        case .signin: HomeScreen()
        //        case .signup: SignupView()
        default: ReportView()
        }
    }

    private var authenticatedTabBar: some View {
        TapBarButtonContainer(
            tabs: [.home, .report, .mood, .profile],
            selectedTab: $selectedTab
        )
    }

    private var unauthenticatedTabBar: some View {
        TapBarButtonContainer(
            tabs: [.signin],
            selectedTab: $selectedTab
        )

    }
}

#Preview {
    
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)
    let toaster = Toaster()

    TapBarView()
        .modelContainer(container)
//    .environment(AuthManager(viewContext: context))
//    .environment(SelectedAssignment())
    .environment(SelectedDate())
    .environment(toaster)
    .preferredColorScheme(.dark)
}
