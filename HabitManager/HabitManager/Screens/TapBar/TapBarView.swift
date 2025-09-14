//
//  TapBarView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-24.
//

import SwiftData
import SwiftUI

struct TapBarView: View {
    let modelContainer: ModelContainer
    @Environment(\.colorScheme) private var colorScheme
    //    @Environment(Toaster.self) private var toaster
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
                    if isAuthenticated {  // user.isAuthenticated {
                        authenticatedContent
                    } else {
                        unauthenticatedContent
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            //            if toaster.isToasterVisible {
            //                VStack {
            //                    ToastNotification(
            //                        header: toaster.header,
            //                        message: toaster.message,
            //                        type: toaster.type
            //                    )
            //
            //
            //                    Spacer()
            //                }
            //                .zIndex(1000)
            //            }

            //             Tab Bar
            if isAuthenticated {  // user.isAuthenticated {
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
        case .home: HomeScreen(modelContainer: modelContainer)
        case .report: ReportScreen()
        case .mood: MoodScreen()
        case .history: GitHubStyleCompletionView()
        default: HomeScreen(modelContainer: modelContainer)
        }
    }

    @ViewBuilder
    private var unauthenticatedContent: some View {

        switch selectedTab {
        case .signin: HomeScreen(modelContainer: modelContainer)
        //        case .signup: SignupView()
        default: ReportScreen()
        }
    }

    private var authenticatedTabBar: some View {
        TapBarButtonContainer(
            tabs: [.home, .report, .mood, .history],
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

    TapBarView(modelContainer: container)
        .modelContainer(container)
        .environment(MoodTracker(modelContext: container.mainContext))
        //    .environment(AuthManager(viewContext: context))
        //    .environment(SelectedAssignment())
        .preferredColorScheme(.dark)
}

struct TapBarContainerView<Content: View>: View {
    
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }

    var body: some View {
        // Content area
        content
//            .frame(maxWidth: .infinity )
            .background(
                SchemeBackgroundView(
                    shape: RoundedRectangle(cornerRadius: 50)
                )
            )
    }
}

struct SchemeBackgroundView<S: Shape>: View {
    @Environment(\.colorScheme) private var colorScheme
    var shape: S
    var distanceHorizontalEdge: CGFloat = 30

    var body: some View {
        shape
            .fill(Color.backgroundPrimary(for: colorScheme))
            .overlay(
                shape
                    .darkStroke().opacity(0.6)
            )
            .frame(width: UIScreen.main.bounds.width - distanceHorizontalEdge)
            .adaptiveShadowStart(for: colorScheme)
    }
}
 
