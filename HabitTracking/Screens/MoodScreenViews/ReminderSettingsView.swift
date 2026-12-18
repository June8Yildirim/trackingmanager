//
//  ReminderSettingsView.swift
//  HabitTracking
//
//  App-wide reminders: the daily mood check-in and the Sunday weekly recap.
//  (Habit reminders are set per habit in Add/Edit Habit.)
//

import SwiftUI

struct ReminderSettingsView: View {
    @Environment(\.openURL) private var openURL

    @AppStorage(NotificationManager.moodReminderEnabledKey) private var isEnabled = false
    @AppStorage(NotificationManager.moodReminderMinutesKey) private var minutes = NotificationManager.defaultMoodReminderMinutes
    @AppStorage(NotificationManager.weeklyRecapEnabledKey) private var isRecapEnabled = false

    @State private var isPermissionDenied = false

    private var time: Binding<Date> {
        Binding {
            Calendar.current.date(byAdding: .minute, value: minutes, to: Calendar.current.startOfDay(for: Date())) ?? Date()
        } set: { newValue in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            minutes = (parts.hour ?? 20) * 60 + (parts.minute ?? 0)
        }
    }

    /// A page inside Settings (Settings → Reminders); it has no navigation stack of its own.
    var body: some View {
            Form {
                Section {
                    Toggle("Daily check-in", isOn: $isEnabled)
                    if isEnabled {
                        DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Mood")
                } footer: {
                    Text("A gentle reminder to log how your day went. It's skipped on days you've already logged your mood.")
                }

                Section {
                    Toggle("Weekly recap", isOn: $isRecapEnabled)
                } header: {
                    Text("Recap")
                } footer: {
                    Text("Sunday at 7 PM: how many habits you finished and how your mood went, with a link to your report.")
                }

                if isPermissionDenied {
                    Section {
                        Button("Turn On Notifications in Settings") {
                            if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                                openURL(url)
                            }
                        }
                    } footer: {
                        Text("Notifications are turned off for this app.")
                    }
                }
            }
            .navigationTitle("Reminders")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: isEnabled) { updateReminders() }
            .onChange(of: isRecapEnabled) { updateReminders() }
            .onChange(of: minutes) {
                Task { await NotificationManager.shared.refreshAll() }
            }
    }

    private func updateReminders() {
        Task {
            if isEnabled || isRecapEnabled {
                isPermissionDenied = !(await NotificationManager.shared.requestAuthorization())
            } else {
                isPermissionDenied = false
            }
            await NotificationManager.shared.refreshAll()
        }
    }
}

#Preview {
    NavigationStack { ReminderSettingsView() }
}
