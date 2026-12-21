//
//  AppVersionChecker.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-03-20.
//

import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// The app's numeric App Store ID, in one place (used by the update check and Settings).
enum AppStoreInfo {
    static let id = "6757522855"
}

@MainActor
@Observable
class AppVersionChecker {

    static let shared = AppVersionChecker()

    private(set) var isUpdateAvailable = false
    private(set) var latestVersion: String?
    private(set) var currentVersion: String
    private(set) var isChecking = false

    private var appStoreURL: URL?

    private var appStoreID: String { AppStoreInfo.id }
    /// Look the version up at most once a day.
    private static let lastCheckKey = "appVersionChecker.lastCheck"

    private init() {
        currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    func checkForUpdates() async {
        guard !isChecking, !appStoreID.isEmpty else { return }
        let defaults = UserDefaults.standard
        if let last = defaults.object(forKey: Self.lastCheckKey) as? Date,
           Date().timeIntervalSince(last) < 24 * 60 * 60, !isUpdateAvailable {
            return
        }
        isChecking = true
        defer { isChecking = false }

        do {
            let country = Locale.current.region?.identifier.lowercased() ?? "us"
            guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(appStoreID)&country=\(country)") else { return }
            let (data, response) = try await URLSession.shared.data(from: url)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return }
            defaults.set(Date(), forKey: Self.lastCheckKey)

            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let results = json["results"] as? [[String: Any]],
                  let storeVersion = results.first?["version"] as? String else { return }

            latestVersion = storeVersion
            if let trackUrl = results.first?["trackViewUrl"] as? String {
                appStoreURL = URL(string: trackUrl)
            }
            isUpdateAvailable = isVersionGreater(storeVersion, than: currentVersion)
        } catch {
            print("Version check error: \(error)")
        }
    }

    func openAppStore() {
        guard let url = appStoreURL ?? URL(string: "https://apps.apple.com/app/id\(appStoreID)") else { return }
        UIApplication.shared.open(url)
    }

    private func isVersionGreater(_ v1: String, than v2: String) -> Bool {
        let c1 = v1.split(separator: ".").compactMap { Int($0) }
        let c2 = v2.split(separator: ".").compactMap { Int($0) }
        for i in 0..<max(c1.count, c2.count) {
            let a = i < c1.count ? c1[i] : 0
            let b = i < c2.count ? c2[i] : 0
            if a != b { return a > b }
        }
        return false
    }
}
