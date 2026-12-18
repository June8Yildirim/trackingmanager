//
//  FocusSettingsScreen.swift
//  HabitTracking
//
//  Pomodoro lengths, sounds, keep-awake, notes, and how to use the timer from
//  Focus modes, Siri and Control Center.
//

import SwiftUI
import UniformTypeIdentifiers

struct FocusSettingsScreen: View {
    @Bindable private var settings = FocusSettings.shared
    private let session = FocusSession.shared
    @State private var tracks = FocusMusicLibrary.tracks()
    @State private var isImporting = false
    @State private var importError: String?

    var body: some View {
        Form {
            Section {
                Toggle("Pomodoro cycles", isOn: $settings.cyclesEnabled)
                    .disabled(session.isMidSession)
                if settings.cyclesEnabled {
                    Stepper("Short break: \(settings.shortBreakMinutes) min",
                            value: $settings.shortBreakMinutes, in: 1...30)
                    Stepper("Long break: \(settings.longBreakMinutes) min",
                            value: $settings.longBreakMinutes, in: 5...60, step: 5)
                    Stepper("Long break after \(settings.roundsBeforeLongBreak) rounds",
                            value: $settings.roundsBeforeLongBreak, in: 2...8)
                    Toggle("Start breaks automatically", isOn: $settings.autoStartBreaks)
                    Toggle("Start focus rounds automatically", isOn: $settings.autoStartFocus)
                }
            } header: {
                Text("Cycles")
            } footer: {
                Text(settings.cyclesEnabled
                     ? "Set the focus length on the dial. Rounds that start on their own stop after the long break, so a cycle never runs on forever."
                     : "One focus session at a time, with no breaks.")
            }

            Section {
                Picker("End sound", selection: $settings.endSound) {
                    ForEach(FocusEndSound.allCases) { Text($0.title).tag($0) }
                }
                Picker("Reminder chime", selection: $settings.intervalMinutes) {
                    Text("Off").tag(0)
                    ForEach([15, 30, 45, 60], id: \.self) { Text("Every \($0) min").tag($0) }
                }
                Picker("Background music", selection: $settings.ambient) {
                    ForEach(FocusAmbientSound.allCases) { Text($0.title).tag($0) }
                }
                if settings.ambient != .off {
                    HStack {
                        Image(systemName: "speaker.fill").foregroundStyle(.secondary)
                        Slider(value: $settings.ambientVolume, in: 0...1)
                            .accessibilityLabel("Music volume")
                        Image(systemName: "speaker.wave.3.fill").foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Sound")
            } footer: {
                Text("The reminder chime plays the end sound during long focus rounds, counted from the start of the round. Your music plays during focus rounds, also with the screen locked, and mixes with other audio.")
            }

            if settings.ambient == .music {
                musicSection
            }

            Section {
                Toggle("Keep screen awake", isOn: $settings.keepAwake)
                Toggle("Ask what I worked on", isOn: $settings.askForNotes)
            } footer: {
                Text("The screen stays on while a session runs and the Focus tab is open. Notes show up in Focus Stats.")
            }

            Section("Focus modes") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Start the timer when a Focus turns on")
                        .font(.subheadline.weight(.medium))
                    Text("In Settings → Focus, pick a Focus (like Work), tap Add Filter, choose Habitizer, and turn on “Start a focus session”. iOS doesn't let apps turn a Focus on themselves, so this works the other way around.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 2)
            }

            Section("Siri, Shortcuts & Control Center") {
                Label("“Start a focus session in Habitizer”", systemImage: "waveform")
                Label("“Start focus on Reading in Habitizer”", systemImage: "waveform")
                Label("“Pause focus in Habitizer”", systemImage: "waveform")
                Label("Add the Start Focus control in Control Center", systemImage: "switch.2")
            }
            .font(.subheadline)
        }
        .navigationTitle("Focus Timer")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: settings.endSound) { _, sound in FocusSoundPlayer.shared.playEnd(sound) }
        .onChange(of: settings.ambient) { session.syncAmbient() }
        .onChange(of: settings.ambientVolume) { session.syncAmbient() }
        .onChange(of: settings.musicTrack) { session.syncAmbient() }
        .onChange(of: settings.intervalMinutes) { session.intervalSettingChanged() }
        .fileImporter(isPresented: $isImporting, allowedContentTypes: [.audio],
                      allowsMultipleSelection: true, onCompletion: importFiles)
        .alert("Couldn't import", isPresented: .init(get: { importError != nil },
                                                    set: { if !$0 { importError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importError ?? "")
        }
        .onChange(of: settings.cyclesEnabled) { session.cyclesSettingChanged() }
    }
}

// MARK: - My music

private extension FocusSettingsScreen {
    var musicSection: some View {
        Section {
            if tracks.isEmpty {
                Text("No music yet. Import MP3, M4A, WAV or AAC files from Files, iCloud Drive or a USB drive.")
                    .foregroundStyle(.secondary)
            } else {
                trackRow(title: "Play all in order", icon: "repeat", track: nil)
                ForEach(tracks, id: \.self) { track in
                    trackRow(title: FocusMusicLibrary.displayName(track), icon: "music.note", track: track)
                }
                .onDelete(perform: deleteTracks)
            }
            Button {
                isImporting = true
            } label: {
                Label("Import audio files", systemImage: "square.and.arrow.down")
            }
        } header: {
            Text("My music")
        } footer: {
            Text("Files are copied into Habitizer and stay on this iPhone. A single track repeats until the round ends. Swipe left to remove one.")
        }
    }

    func trackRow(title: String, icon: String, track: String?) -> some View {
        Button {
            settings.musicTrack = track
        } label: {
            HStack {
                Label(title, systemImage: icon)
                    .foregroundStyle(.primary)
                Spacer()
                if settings.musicTrack == track {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                        .fontWeight(.semibold)
                }
            }
        }
        .accessibilityAddTraits(settings.musicTrack == track ? .isSelected : [])
    }

    func importFiles(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            var failed: [String] = []
            var lastImported: String?
            for url in urls {
                do {
                    lastImported = try FocusMusicLibrary.importFile(from: url)
                } catch {
                    failed.append(url.lastPathComponent)
                }
            }
            tracks = FocusMusicLibrary.tracks()
            // Importing a single file selects it, so it's what plays next.
            if urls.count == 1, let lastImported { settings.musicTrack = lastImported }
            if !failed.isEmpty {
                importError = "\(failed.joined(separator: ", ")) couldn't be copied. Check the file is downloaded and try again."
            }
        case .failure(let error):
            importError = error.localizedDescription
        }
    }

    func deleteTracks(at offsets: IndexSet) {
        for track in offsets.map({ tracks[$0] }) {
            FocusSoundPlayer.shared.musicRemoved(track)
            FocusMusicLibrary.delete(track)
            if settings.musicTrack == track { settings.musicTrack = nil }
        }
        tracks = FocusMusicLibrary.tracks()
        session.syncAmbient()
    }
}

#Preview {
    NavigationStack { FocusSettingsScreen() }
}
