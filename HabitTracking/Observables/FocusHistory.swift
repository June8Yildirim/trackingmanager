//
//  FocusHistory.swift
//  HabitTracking
//
//  Finished focus sessions, for stats and notes. Kept in a JSON file on this device
//  (not in SwiftData), so the CloudKit-synced schema stays as it is.
//

import Foundation
import Observation

nonisolated struct FocusRecord: Codable, Identifiable, Hashable {
    var id = UUID()
    var start: Date
    var end: Date
    var seconds: Int
    var habitID: UUID?
    var habitName: String?
    var note: String?
}

@MainActor
@Observable
final class FocusHistory {
    static let shared = FocusHistory()

    /// Newest first.
    private(set) var records: [FocusRecord] = []

    @ObservationIgnored private let fileURL: URL? = {
        guard let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("FocusHistory.json")
    }()

    private init() {
        guard let fileURL, let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode([FocusRecord].self, from: data) else { return }
        records = saved.sorted { $0.end > $1.end }
    }

    // MARK: Changes

    func add(_ record: FocusRecord) {
        records.insert(record, at: 0)
        save()
    }

    func setNote(_ note: String, for id: UUID) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        records[index].note = trimmed.isEmpty ? nil : trimmed
        save()
    }

    func delete(ids: Set<UUID>) {
        records.removeAll { ids.contains($0.id) }
        save()
    }

    func record(id: UUID) -> FocusRecord? {
        records.first { $0.id == id }
    }

    // MARK: Stats

    func seconds(on day: Date, calendar: Calendar = .current) -> Int {
        records.filter { calendar.isDate($0.end, inSameDayAs: day) }.reduce(0) { $0 + $1.seconds }
    }

    var todaySeconds: Int { seconds(on: Date()) }

    var weekSeconds: Int {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: Date())) ?? Date()
        return records.filter { $0.end >= start }.reduce(0) { $0 + $1.seconds }
    }

    /// Days in a row with at least one focus session, counting back from today
    /// (or from yesterday when nothing is logged yet today).
    var streak: Int {
        let calendar = Calendar.current
        let days = Set(records.map { calendar.startOfDay(for: $0.end) })
        var day = calendar.startOfDay(for: Date())
        if !days.contains(day) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while days.contains(day) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    /// Focus minutes for each of the last `count` days, oldest first.
    func dailyMinutes(days count: Int) -> [(day: Date, minutes: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<count).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return (day, seconds(on: day, calendar: calendar) / 60)
        }
    }

    /// Minutes per habit over the last 7 days, largest first.
    var weekMinutesByHabit: [(name: String, minutes: Int)] {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: Date())) ?? Date()
        let grouped = Dictionary(grouping: records.filter { $0.end >= start }) { $0.habitName ?? "Just a timer" }
        return grouped.map { (name: $0.key, minutes: $0.value.reduce(0) { $0 + $1.seconds } / 60) }
            .sorted { $0.minutes > $1.minutes }
    }

    private func save() {
        guard let fileURL, let data = try? JSONEncoder().encode(records) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}

enum FocusFormat {
    /// "1h 25m", "25m" or "0m".
    static func duration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let h = minutes / 60, m = minutes % 60
        if h > 0 { return m > 0 ? "\(h)h \(m)m" : "\(h)h" }
        return "\(m)m"
    }
}
