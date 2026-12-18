//
//  FocusSettings.swift
//  HabitTracking
//
//  Preferences for the focus timer, saved to UserDefaults.
//

import Foundation
import Observation

@MainActor
@Observable
final class FocusSettings {
    static let shared = FocusSettings()

    @ObservationIgnored private let defaults = UserDefaults.standard

    /// Pomodoro mode: focus rounds with short breaks, and a long break after a set number of rounds.
    var cyclesEnabled: Bool { didSet { defaults.set(cyclesEnabled, forKey: Key.cycles) } }
    var shortBreakMinutes: Int { didSet { defaults.set(shortBreakMinutes, forKey: Key.shortBreak) } }
    var longBreakMinutes: Int { didSet { defaults.set(longBreakMinutes, forKey: Key.longBreak) } }
    var roundsBeforeLongBreak: Int { didSet { defaults.set(roundsBeforeLongBreak, forKey: Key.rounds) } }
    var autoStartBreaks: Bool { didSet { defaults.set(autoStartBreaks, forKey: Key.autoBreaks) } }
    var autoStartFocus: Bool { didSet { defaults.set(autoStartFocus, forKey: Key.autoFocus) } }

    var endSound: FocusEndSound { didSet { defaults.set(endSound.rawValue, forKey: Key.endSound) } }
    var ambient: FocusAmbientSound { didSet { defaults.set(ambient.rawValue, forKey: Key.ambient) } }
    var ambientVolume: Double { didSet { defaults.set(ambientVolume, forKey: Key.volume) } }
    /// Minutes between reminder chimes during a focus round; 0 turns them off.
    var intervalMinutes: Int { didSet { defaults.set(intervalMinutes, forKey: Key.interval) } }
    /// The imported file to play for "My music", or nil to play them all in turn.
    var musicTrack: String? { didSet { defaults.set(musicTrack, forKey: Key.musicTrack) } }

    var keepAwake: Bool { didSet { defaults.set(keepAwake, forKey: Key.keepAwake) } }
    var askForNotes: Bool { didSet { defaults.set(askForNotes, forKey: Key.notes) } }

    private enum Key {
        static let cycles = "focus.cyclesEnabled"
        static let shortBreak = "focus.shortBreakMinutes"
        static let longBreak = "focus.longBreakMinutes"
        static let rounds = "focus.roundsBeforeLongBreak"
        static let autoBreaks = "focus.autoStartBreaks"
        static let autoFocus = "focus.autoStartFocus"
        static let endSound = "focus.endSound"
        static let ambient = "focus.ambient"
        static let volume = "focus.ambientVolume"
        static let musicTrack = "focus.musicTrack"
        static let interval = "focus.intervalMinutes"
        static let keepAwake = "focus.keepAwake"
        static let notes = "focus.askForNotes"
    }

    private init() {
        let d = UserDefaults.standard
        d.register(defaults: [
            Key.cycles: true,
            Key.shortBreak: 5,
            Key.longBreak: 15,
            Key.rounds: 4,
            Key.autoBreaks: true,
            Key.autoFocus: false,
            Key.endSound: FocusEndSound.chime.rawValue,
            Key.ambient: FocusAmbientSound.off.rawValue,
            Key.volume: 0.5,
            Key.interval: 30,
            Key.keepAwake: false,
            Key.notes: true
        ])
        cyclesEnabled = d.bool(forKey: Key.cycles)
        shortBreakMinutes = d.integer(forKey: Key.shortBreak)
        longBreakMinutes = d.integer(forKey: Key.longBreak)
        roundsBeforeLongBreak = d.integer(forKey: Key.rounds)
        autoStartBreaks = d.bool(forKey: Key.autoBreaks)
        autoStartFocus = d.bool(forKey: Key.autoFocus)
        endSound = FocusEndSound(rawValue: d.string(forKey: Key.endSound) ?? "") ?? .chime
        ambient = FocusAmbientSound(rawValue: d.string(forKey: Key.ambient) ?? "") ?? .off
        ambientVolume = d.double(forKey: Key.volume)
        musicTrack = d.string(forKey: Key.musicTrack)
        intervalMinutes = d.integer(forKey: Key.interval)
        keepAwake = d.bool(forKey: Key.keepAwake)
        askForNotes = d.bool(forKey: Key.notes)
    }
}
