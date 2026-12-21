//
//  DataExporter.swift
//  HabitTracking
//
//  Exports the user's data so they can keep a copy or move it elsewhere:
//  CSV (one row per check-in, opens in Numbers / Excel / Sheets) and
//  JSON (everything: habits, check-ins, moods and focus sessions).
//

import Foundation
import SwiftData

@MainActor
enum DataExporter {
    enum Format: String, CaseIterable, Identifiable {
        case csv, json
        var id: String { rawValue }
        var title: String { self == .csv ? "Spreadsheet (CSV)" : "Full backup (JSON)" }
        var icon: String { self == .csv ? "tablecells" : "curlybraces" }
    }

    /// Writes the export to a temporary file and returns its URL, ready to share.
    static func export(_ format: Format, context: ModelContext) throws -> URL {
        let habits = (try? context.fetch(FetchDescriptor<Habit>(sortBy: [SortDescriptor(\.createdAt)]))) ?? []
        let data: Data
        switch format {
        case .csv:
            data = Data(csv(habits: habits).utf8)
        case .json:
            let moods = (try? context.fetch(FetchDescriptor<Mood>(sortBy: [SortDescriptor(\.moodDate)]))) ?? []
            data = try json(habits: habits, moods: moods, focus: FocusHistory.shared.records)
        }
        let stamp = dayFormatter.string(from: Date())
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Habitizer-\(stamp).\(format.rawValue)")
        try data.write(to: url, options: .atomic)
        return url
    }

    // MARK: CSV

    static func csv(habits: [Habit]) -> String {
        var rows = [["Date", "Habit", "Category", "Tags", "Type", "Value", "Target", "Unit", "Status", "Mood", "Notes"]]
        let checkIns = habits.flatMap { habit in (habit.completions ?? []).map { (habit, $0) } }
            .sorted { $0.1.date < $1.1.date }
        for (habit, completion) in checkIns {
            rows.append([
                dayFormatter.string(from: completion.date),
                habit.name,
                habit.category.rawValue,
                habit.tagList.joined(separator: "; "),
                habit.type.rawValue,
                String(completion.value),
                String(habit.targetValue),
                habit.unit ?? "",
                completion.status.rawValue,
                completion.mood.map(String.init) ?? "",
                completion.notes ?? ""
            ])
        }
        return rows.map { $0.map(escape).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    /// Quotes a field when it holds a comma, quote or line break (RFC 4180). A leading
    /// =, +, - or @ is prefixed with ' so spreadsheets don't run it as a formula.
    private static func escape(_ field: String) -> String {
        var value = field
        if let first = value.first, "=+-@".contains(first) { value = "'" + value }
        guard value.contains(where: { ",\"\r\n".contains($0) }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    // MARK: JSON

    private struct Backup: Encodable {
        let app = "Habitizer"
        let formatVersion = 1
        let exportedAt: Date
        let habits: [HabitDTO]
        let moods: [MoodDTO]
        let focusSessions: [FocusRecord]
    }

    private struct HabitDTO: Encodable {
        let id: UUID
        let name: String
        let description: String?
        let category: String
        let frequency: String
        let type: String
        let status: String
        let targetValue: Int
        let unit: String?
        let icon: String
        let colorHex: String
        let customDays: [Int]?
        let monthlyDay: Int?
        let tags: [String]
        let reminderTime: Date?
        let startDate: Date
        let endDate: Date?
        let createdAt: Date
        let currentStreak: Int
        let longestStreak: Int
        let totalCompletions: Int
        let checkIns: [CheckInDTO]
    }

    private struct CheckInDTO: Encodable {
        let date: Date
        let value: Int
        let status: String
        let notes: String?
        let mood: Int?
    }

    private struct MoodDTO: Encodable {
        let date: Date
        let mood: String
        let note: String?
        let tags: [String]
    }

    static func json(habits: [Habit], moods: [Mood], focus: [FocusRecord]) throws -> Data {
        let backup = Backup(
            exportedAt: Date(),
            habits: habits.map { h in
                HabitDTO(
                    id: h.id, name: h.name, description: h.habitDescription,
                    category: h.category.rawValue, frequency: h.frequency.rawValue,
                    type: h.type.rawValue, status: h.status.rawValue,
                    targetValue: h.targetValue, unit: h.unit, icon: h.icon, colorHex: h.colorHex,
                    customDays: h.customFrequencyDays?.map(\.rawValue),
                    monthlyDay: h.monthlyDay,
                    tags: h.tagList,
                    reminderTime: h.isReminderEnabled ? h.reminderTime : nil,
                    startDate: h.startDate, endDate: h.endDate, createdAt: h.createdAt,
                    currentStreak: h.currentStreak, longestStreak: h.longestStreak,
                    totalCompletions: h.totalCompletions,
                    checkIns: (h.completions ?? []).sorted { $0.date < $1.date }.map {
                        CheckInDTO(date: $0.date, value: $0.value, status: $0.status.rawValue,
                                   notes: $0.notes, mood: $0.mood)
                    }
                )
            },
            moods: moods.map {
                MoodDTO(date: $0.moodDate, mood: $0.moodType.rawValue,
                        note: ($0.note?.isEmpty ?? true) ? nil : $0.note, tags: $0.tagValues)
            },
            focusSessions: focus
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(backup)
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
