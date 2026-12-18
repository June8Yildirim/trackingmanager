//
//  UpdateAvailableView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-03-20.
//

import SwiftUI

// Persistent, non-dismissible update banner shown at the top of the screen.
// Remains visible until the installed version matches the App Store version.
struct ForceUpdateBanner: View {
    @State private var versionChecker = AppVersionChecker.shared

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "arrow.down.app.fill")
                .font(.title2)
                .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 2) {
                Text("Update Available")
                    .font(.subheadline).bold()
                    .foregroundStyle(.white)
                if let v = versionChecker.latestVersion {
                    Text("Version \(v) is ready to install")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }

            Spacer()

            Button {
                versionChecker.openAppStore()
            } label: {
                Text("Update Now")
                    .font(.subheadline).bold()
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.white)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            LinearGradient(
                colors: [Color.orange, Color.accentSecondary],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
}

#Preview("Force Update Banner") {
    VStack {
        ForceUpdateBanner()
        Spacer()
        Text("App Content")
    }
}
