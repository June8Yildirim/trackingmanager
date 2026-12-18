//
//  FocusSoundPlayer.swift
//  HabitTracking
//
//  End-of-session sounds and the user's own background music for the focus timer.
//  The end sounds are synthesised into Library/Sounds on first use (where notifications
//  can play them too); background music is audio files the user imported.
//

import AVFoundation
import UserNotifications

nonisolated enum FocusEndSound: String, CaseIterable, Identifiable {
    case chime, bell, digital, none

    var id: String { rawValue }
    var title: String {
        switch self {
        case .chime: "Chime"
        case .bell: "Bell"
        case .digital: "Digital"
        case .none: "None"
        }
    }
    var fileName: String { "focus-\(rawValue).wav" }
}

nonisolated enum FocusAmbientSound: String, CaseIterable, Identifiable {
    case off, music

    var id: String { rawValue }
    var title: String {
        switch self {
        case .off: "Off"
        case .music: "My music"
        }
    }
}

/// Audio files the user imported for focus sessions. They're copied into
/// Application Support/FocusMusic, so they stay on this device and work offline.
nonisolated enum FocusMusicLibrary {
    static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("FocusMusic", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// File names, sorted by name.
    static func tracks() -> [String] {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        return files.filter { !$0.hasPrefix(".") }
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    static func url(for track: String) -> URL {
        directory.appendingPathComponent(track)
    }

    /// The name shown in lists: the file name without its extension.
    static func displayName(_ track: String) -> String {
        (track as NSString).deletingPathExtension
    }

    /// Copies a picked file in and returns its stored name. A file with the same name
    /// is replaced.
    @discardableResult
    static func importFile(from source: URL) throws -> String {
        let scoped = source.startAccessingSecurityScopedResource()
        defer { if scoped { source.stopAccessingSecurityScopedResource() } }

        let name = source.lastPathComponent
        let destination = url(for: name)
        var coordinatorError: NSError?
        var copyError: Error?
        // The coordinator downloads iCloud Drive files that aren't on the device yet.
        NSFileCoordinator().coordinate(readingItemAt: source, options: .withoutChanges, error: &coordinatorError) { readURL in
            do {
                if FileManager.default.fileExists(atPath: destination.path) {
                    try FileManager.default.removeItem(at: destination)
                }
                try FileManager.default.copyItem(at: readURL, to: destination)
            } catch {
                copyError = error
            }
        }
        if let error = coordinatorError ?? copyError { throw error }
        return name
    }

    static func delete(_ track: String) {
        try? FileManager.default.removeItem(at: url(for: track))
    }
}

@MainActor
final class FocusSoundPlayer {
    static let shared = FocusSoundPlayer()

    private var endPlayer: AVAudioPlayer?
    private var ambientKind: FocusAmbientSound = .off
    private var musicPlayer: AVAudioPlayer?
    private var musicTrack: String?
    private var musicQueue: [String] = []
    private let musicDelegate = MusicDelegate()

    private var soundsDirectory: URL? {
        FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first?
            .appendingPathComponent("Sounds", isDirectory: true)
    }

    // MARK: End sound

    /// Writes any missing end sounds into Library/Sounds.
    func prepareSounds() {
        guard let dir = soundsDirectory else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for sound in FocusEndSound.allCases where sound != .none {
            let url = dir.appendingPathComponent(sound.fileName)
            if !FileManager.default.fileExists(atPath: url.path) {
                try? ToneSynth.wav(for: sound).write(to: url)
            }
        }
    }

    func playEnd(_ sound: FocusEndSound) {
        guard sound != .none, let dir = soundsDirectory else { return }
        prepareSounds()
        endPlayer = try? AVAudioPlayer(contentsOf: dir.appendingPathComponent(sound.fileName))
        endPlayer?.play()
    }

    /// The sound for a notification, or nil for a silent one.
    func notificationSound(_ sound: FocusEndSound) -> UNNotificationSound? {
        guard sound != .none else { return nil }
        prepareSounds()
        return UNNotificationSound(named: UNNotificationSoundName(sound.fileName))
    }

    // MARK: Background sound

    /// - Parameter track: the imported file to play, or nil to play every imported file in turn.
    func setAmbient(_ kind: FocusAmbientSound, volume: Float, track: String? = nil) {
        switch kind {
        case .off: stopAmbient()
        case .music: playMusic(track: track, volume: volume)
        }
    }

    func stopAmbient() {
        let wasPlaying = musicPlayer?.isPlaying == true
        ambientKind = .off
        pauseMusic(reset: false)
        if wasPlaying {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    // MARK: Imported music

    /// Plays one track on repeat, or every track in order (then from the top again).
    /// Pausing keeps the position, so resuming a session carries on mid-song.
    private func playMusic(track: String?, volume: Float) {
        ambientKind = .music

        let all = FocusMusicLibrary.tracks()
        let queue = track.map { all.contains($0) ? [$0] : [] } ?? all
        guard !queue.isEmpty else { pauseMusic(reset: true); return }

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, options: [.mixWithOthers])
        try? session.setActive(true)

        // Same selection as before: just resume and apply the volume.
        if queue == musicQueue, let player = musicPlayer {
            player.volume = volume
            if !player.isPlaying { player.play() }
            return
        }
        musicQueue = queue
        startTrack(queue[0], volume: volume)
    }

    private func startTrack(_ track: String, volume: Float) {
        guard let player = try? AVAudioPlayer(contentsOf: FocusMusicLibrary.url(for: track)) else {
            print("❌ Couldn't play \(track)")
            return
        }
        player.numberOfLoops = musicQueue.count == 1 ? -1 : 0
        player.volume = volume
        player.delegate = musicDelegate
        musicDelegate.onFinish = { [weak self] in self?.playNextTrack() }
        player.prepareToPlay()
        player.play()
        musicPlayer = player
        musicTrack = track
    }

    private func playNextTrack() {
        guard ambientKind == .music, let current = musicTrack, !musicQueue.isEmpty else { return }
        let index = musicQueue.firstIndex(of: current) ?? -1
        let next = musicQueue[(index + 1) % musicQueue.count]
        startTrack(next, volume: musicPlayer?.volume ?? 0.5)
    }

    private func pauseMusic(reset: Bool) {
        musicPlayer?.pause()
        if reset {
            musicPlayer = nil
            musicTrack = nil
            musicQueue = []
        }
    }

    /// Forgets a deleted file so it isn't resumed.
    func musicRemoved(_ track: String) {
        if musicQueue.contains(track) { pauseMusic(reset: true) }
    }
}

/// AVAudioPlayer's delegate must be an NSObject; this one just reports the end of a track.
private final class MusicDelegate: NSObject, AVAudioPlayerDelegate {
    var onFinish: (@MainActor () -> Void)?

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.onFinish?() }
    }
}

// MARK: - Tone synthesis

nonisolated enum ToneSynth {
    private static let rate = 44_100.0

    static func wav(for sound: FocusEndSound) -> Data {
        var samples: [Float]
        switch sound {
        case .chime:
            samples = silence(1.8)
            add(tone(880.0, duration: 1.4, decay: 3.0), to: &samples, at: 0)
            add(tone(1318.5, duration: 1.6, decay: 2.5), to: &samples, at: 0.22)
        case .bell:
            samples = silence(2.6)
            let base = 523.25
            let partials: [(ratio: Double, amp: Float, decay: Double)] =
                [(1, 1, 1.2), (2, 0.6, 1.8), (2.76, 0.4, 2.4), (5.4, 0.25, 3.5), (8.93, 0.15, 5)]
            for p in partials {
                add(tone(base * p.ratio, duration: 2.5, decay: p.decay).map { $0 * p.amp }, to: &samples, at: 0)
            }
        case .digital:
            samples = silence(1.2)
            for (i, start) in [0.0, 0.18, 0.36, 0.7, 0.88, 1.06].enumerated() where i < 6 {
                add(tone(1046.5, duration: 0.11, decay: 0, square: true), to: &samples, at: start)
            }
        case .none:
            samples = silence(0.1)
        }
        normalize(&samples, peak: 0.8)
        return encode(samples)
    }

    private static func silence(_ seconds: Double) -> [Float] {
        Array(repeating: 0, count: Int(seconds * rate))
    }

    private static func tone(_ frequency: Double, duration: Double, decay: Double, square: Bool = false) -> [Float] {
        let count = Int(duration * rate)
        let attack = Int(0.005 * rate)
        let release = Int(0.01 * rate)
        return (0..<count).map { i in
            let t = Double(i) / rate
            var v = sin(2 * .pi * frequency * t)
            if square { v += sin(2 * .pi * frequency * 3 * t) / 3 }
            var envelope = decay > 0 ? exp(-decay * t) : 1
            if i < attack { envelope *= Double(i) / Double(attack) }
            if i > count - release { envelope *= Double(count - i) / Double(release) }
            return Float(v * envelope)
        }
    }

    private static func add(_ tone: [Float], to samples: inout [Float], at start: Double) {
        let offset = Int(start * rate)
        for (i, v) in tone.enumerated() where offset + i < samples.count {
            samples[offset + i] += v
        }
    }

    private static func normalize(_ samples: inout [Float], peak: Float) {
        let maxValue = samples.map(abs).max() ?? 0
        guard maxValue > 0 else { return }
        let scale = peak / maxValue
        for i in samples.indices { samples[i] *= scale }
    }

    /// 16-bit mono PCM WAV.
    private static func encode(_ samples: [Float]) -> Data {
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        let byteCount = UInt32(samples.count * 2)
        data.append(contentsOf: Array("RIFF".utf8)); append(UInt32(36) + byteCount)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); append(UInt32(16))
        append(UInt16(1)); append(UInt16(1))                 // PCM, mono
        append(UInt32(rate)); append(UInt32(rate) * 2)        // sample rate, byte rate
        append(UInt16(2)); append(UInt16(16))                 // block align, bits per sample
        data.append(contentsOf: Array("data".utf8)); append(byteCount)
        for s in samples {
            append(Int16(max(-1, min(1, s)) * Float(Int16.max)))
        }
        return data
    }
}
