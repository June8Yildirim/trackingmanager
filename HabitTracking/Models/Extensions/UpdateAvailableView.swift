//
//  UpdateAvailableView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-03-20.
//

import SwiftUI

/// Replaces the whole app while a newer version is on the App Store. It can't be dismissed:
/// it goes away once the installed version catches up.
struct UpdateRequiredView: View {
    @Environment(\.colorScheme) private var colorScheme
    private let versionChecker = AppVersionChecker.shared

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 28) {
                    Image(systemName: "arrow.down.app.fill")
                        .font(.system(size: 76))
                        .foregroundStyle(Color.accent.gradient)
                        .accessibilityHidden(true)
                    VStack(spacing: 10) {
                        Text("Update to continue")
                            .font(.largeTitle.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text("A new version of Habitizer is on the App Store. Your habits and history stay as they are.")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                    if let latest = versionChecker.latestVersion {
                        Text("Installed \(versionChecker.currentVersion), latest \(latest)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(32)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                versionChecker.openAppStore()
            } label: {
                Text("Update on the App Store")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 16))
            .frame(maxWidth: 560)
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Color.backgroundPrimary(for: colorScheme).ignoresSafeArea())
        .tint(Color.accent)
    }
}

#Preview("Update Required") {
    UpdateRequiredView()
}
