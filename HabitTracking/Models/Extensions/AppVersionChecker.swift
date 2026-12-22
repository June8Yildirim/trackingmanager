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

/// Compares the installed version with the App Store's. While a newer one is out,
/// `isUpdateAvailable` is true and `UpdateRequiredView` replaces the whole app.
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
    // The last answer is kept, so relaunching (or going offline) doesn't lift the update screen
    private static let storeVersionKey = "appVersionChecker.storeVersion"
    private static let storeMinimumOSKey = "appVersionChecker.storeMinimumOS"
    private static let storeURLKey = "appVersionChecker.storeURL"

    private init() {
        currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let defaults = UserDefaults.standard
        #if DEBUG
        if let version = Self.debugStoreVersion {
            apply(storeVersion: version, minimumOS: nil, url: nil)
            return
        }
        #endif
        apply(storeVersion: defaults.string(forKey: Self.storeVersionKey),
              minimumOS: defaults.string(forKey: Self.storeMinimumOSKey),
              url: defaults.string(forKey: Self.storeURLKey))
    }

    #if DEBUG
    /// Debug builds: `-debugStoreVersion 99.0` pretends that version is on the App Store
    private static var debugStoreVersion: String? { UserDefaults.standard.string(forKey: "debugStoreVersion") }
    #endif

    private func apply(storeVersion: String?, minimumOS: String?, url: String?) {
        latestVersion = storeVersion
        appStoreURL = url.flatMap { URL(string: $0) }
        guard let storeVersion else {
            isUpdateAvailable = false
            return
        }
        // Never lock out a device whose iOS is too old to install the new version
        let os = ProcessInfo.processInfo.operatingSystemVersion
        let deviceOS = "\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)"
        let canInstall = minimumOS.map { !isVersionGreater($0, than: deviceOS) } ?? true
        isUpdateAvailable = canInstall && isVersionGreater(storeVersion, than: currentVersion)
    }

    func checkForUpdates() async {
        guard !isChecking, !appStoreID.isEmpty else { return }
        #if DEBUG
        guard Self.debugStoreVersion == nil else { return }
        #endif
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
            let (data, response) = try await URLSession.shared.data(for: URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData))
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let results = json["results"] as? [[String: Any]] else { return }
            defaults.set(Date(), forKey: Self.lastCheckKey)

            // No listing in this storefront means there's nothing to update to: all nil, which unblocks
            let listing = results.first
            let version = listing?["version"] as? String
            let minimumOS = listing?["minimumOsVersion"] as? String
            let storeURL = listing?["trackViewUrl"] as? String
            defaults.set(version, forKey: Self.storeVersionKey)
            defaults.set(minimumOS, forKey: Self.storeMinimumOSKey)
            defaults.set(storeURL, forKey: Self.storeURLKey)
            apply(storeVersion: version, minimumOS: minimumOS, url: storeURL)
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
