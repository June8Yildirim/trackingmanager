//
//  SettingsScreen.swift
//  HabitTracking
//
//  App-wide settings: appearance, celebrations, reminders, focus, data export, and about.
//  Opened from the gear button on the Home screen.
//

import SwiftUI
import SwiftData
import UIKit
import UserNotifications

/// The app's light/dark choice, applied at the root with `.preferredColorScheme`.
enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    static let storageKey = "app.appearance"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .system: "Automatic"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum AppLinks {
    static let appStoreID = AppStoreInfo.id
    static let writeReview = URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")!
    static let shareApp = URL(string: "https://apps.apple.com/app/id\(appStoreID)")!
    /// Set this once the privacy policy is hosted; the row stays hidden while it's nil.
    static let privacyPolicy: URL? = nil
}

struct SettingsScreen: View {
    /// A page inside Settings that can be opened directly, e.g. Focus from the Focus tab's gear.
    enum Page: Hashable {
        case reminders, focus, moods
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL

    @AppStorage(AppAppearance.storageKey) private var appearance = AppAppearance.system
    @AppStorage("celebrations.enabled") private var celebrationsEnabled = true
    @AppStorage(OnboardingView.completedKey) private var hasCompletedOnboarding = true

    @Query private var habits: [Habit]

    @State private var exportFile: ExportFile?
    @State private var exportError: String?
    @State private var notificationStatus: UNAuthorizationStatus?
    @State private var path: [Page]

    init(startAt page: Page? = nil) {
        _path = State(initialValue: page.map { [$0] } ?? [])
    }

    var body: some View {
        NavigationStack(path: $path) {
            Form {
                Section {
                    ThemePreviewCard(isDark: isDarkBinding)
                        .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                        .listRowBackground(Color.clear)
                    Toggle("Match iPhone setting", isOn: matchSystemBinding)
                    Toggle("Celebrations", isOn: $celebrationsEnabled)
                } header: {
                    Text("Appearance")
                } footer: {
                    Text("Tap or slide the switch on the card's corner to change the theme.")
                }

                Section {
                    NavigationLink(value: Page.reminders) {
                        Label("Mood check-in & weekly recap", systemImage: "bell.badge")
                    }
                    if notificationStatus == .denied {
                        Button {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        } label: {
                            row("Turn on notifications in Settings", icon: "exclamationmark.triangle")
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("Habit reminders are set on each habit: open it and turn on Remind me.")
                }

                Section("Moods") {
                    NavigationLink(value: Page.moods) {
                        Label("Your moods", systemImage: "face.smiling")
                    }
                }

                Section("Focus") {
                    NavigationLink(value: Page.focus) {
                        Label("Focus timer", systemImage: "timer")
                    }
                }

                Section {
                    ForEach(DataExporter.Format.allCases) { format in
                        Button {
                            export(format)
                        } label: {
                            row(format.title, icon: format.icon)
                        }
                    }
                } header: {
                    Text("Your data")
                } footer: {
                    Text("\(habits.count) \(habits.count == 1 ? "habit" : "habits"). The spreadsheet has one row per check-in; the backup also includes moods and focus sessions. Your data syncs privately through your iCloud account.")
                }

                Section("About") {
                    Button {
                        openURL(AppLinks.writeReview)
                    } label: {
                        row("Rate Habitizer", icon: "star")
                    }
                    ShareLink(item: AppLinks.shareApp,
                              message: Text("I'm building better habits with Habitizer.")) {
                        row("Share with a friend", icon: "square.and.arrow.up")
                    }
                    if let privacy = AppLinks.privacyPolicy {
                        Button {
                            openURL(privacy)
                        } label: {
                            row("Privacy policy", icon: "hand.raised")
                        }
                    }
                    Button {
                        dismiss()
                        hasCompletedOnboarding = false
                    } label: {
                        row("Show the welcome tour", icon: "sparkles")
                    }
                    LabeledContent("Version", value: Self.versionString)
                }
            }
            .navigationDestination(for: Page.self) { page in
                Group {
                    switch page {
                    case .reminders: ReminderSettingsView()
                    case .focus: FocusSettingsScreen()
                    case .moods: MoodLibraryView()
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $exportFile) { file in
                ShareSheet(items: [file.url])
                    .presentationDetents([.medium, .large])
            }
            .alert("Couldn't export", isPresented: .init(get: { exportError != nil },
                                                        set: { if !$0 { exportError = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(exportError ?? "")
            }
            .task {
                notificationStatus = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
            }
        }
        // An open sheet doesn't follow the app's theme on its own: apply it here too, so the
        // whole Settings screen changes the moment the switch lands
        .preferredColorScheme(appearance.colorScheme)
    }

    @Environment(\.colorScheme) private var colorScheme

    /// Dark when chosen, or when following an iPhone that's in dark mode. Flipping it picks
    /// Light or Dark explicitly.
    private var isDarkBinding: Binding<Bool> {
        Binding {
            appearance == .dark || (appearance == .system && colorScheme == .dark)
        } set: { dark in
            appearance = dark ? .dark : .light
        }
    }

    private var matchSystemBinding: Binding<Bool> {
        Binding {
            appearance == .system
        } set: { match in
            appearance = match ? .system : (colorScheme == .dark ? .dark : .light)
        }
    }

    private func row(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
    }

    private func export(_ format: DataExporter.Format) {
        do {
            exportFile = ExportFile(url: try DataExporter.export(format, context: modelContext))
        } catch {
            exportError = error.localizedDescription
        }
    }

    private static var versionString: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}

private struct ExportFile: Identifiable {
    let url: URL
    var id: URL { url }
}

/// The system share sheet, for handing an exported file to Files, Mail, AirDrop…
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsScreen()
        .modelContainer(ModelContainer.previewContainer())
}
