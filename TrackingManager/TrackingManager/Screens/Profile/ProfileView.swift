//
//  ProfileView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-24.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)
    ProfileView()
        .environment(Toaster())
        .modelContainer(container)
        .preferredColorScheme(.dark)
}
