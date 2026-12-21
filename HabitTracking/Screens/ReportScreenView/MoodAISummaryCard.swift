//
//  MoodAISummaryCard.swift
//  HabitTracking
//
//  A short, personal summary of the period written by Apple's on-device model (iOS 26+,
//  Apple Intelligence on). Hidden entirely on devices that can't run it — the written
//  Summary card already covers them.
//

import SwiftUI
import FoundationModels

/// Shows the AI summary only when the on-device model is available.
struct MoodAISummarySection: View {
    let insights: MoodInsights
    let periodName: String
    let colorScheme: ColorScheme

    var body: some View {
        if #available(iOS 26.0, *), SystemLanguageModel.default.availability == .available {
            MoodAISummaryCard(insights: insights, periodName: periodName, colorScheme: colorScheme)
        }
    }
}

@available(iOS 26.0, *)
private struct MoodAISummaryCard: View {
    let insights: MoodInsights
    let periodName: String
    let colorScheme: ColorScheme

    private enum Phase: Equatable {
        case loading
        case done(String)
        case failed
    }

    @State private var phase: Phase = .loading

    /// Summaries already written this session, so switching tabs doesn't regenerate them.
    @MainActor private static var cache: [String: String] = [:]

    /// Changes whenever the underlying data changes, which triggers a new summary.
    private var cacheKey: String {
        let latest = insights.entries.map { ($0.updatedAt ?? $0.createdAt).timeIntervalSince1970 }.max() ?? 0
        // The period's first day too, so last month and this month don't share a summary
        let first = insights.entries.map(\.moodDate).min()?.timeIntervalSince1970 ?? 0
        return "\(periodName)-\(Int(first))-\(insights.entries.count)-\(Int(latest))"
    }

    var body: some View {
        RepositoryChartCard(title: "Your \(periodName) in a nutshell", icon: "apple.intelligence", tint: Ink.indigo.color, colorScheme: colorScheme) {
            VStack(alignment: .leading, spacing: 10) {
                switch phase {
                case .loading:
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Writing your summary…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                case .done(let text):
                    Text(text)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                case .failed:
                    HStack {
                        Text("Couldn't write a summary right now")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button("Try again") {
                            Task { await generate(force: true) }
                        }
                        .font(.subheadline)
                    }
                }

                Label("Written by Apple Intelligence on your device", systemImage: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .task(id: cacheKey) {
            await generate(force: false)
        }
    }

    private func generate(force: Bool) async {
        let key = cacheKey
        if !force, let cached = Self.cache[key] {
            phase = .done(cached)
            return
        }
        phase = .loading

        let session = LanguageModelSession(instructions: """
            You are a warm, encouraging wellbeing companion inside a habit and mood tracking app.
            Write a short summary of the user's \(periodName) for them, in the second person ("you").
            Use 3 or 4 sentences in plain, friendly language. Mention one or two concrete patterns from the data
            and end with one small, practical suggestion for the next \(periodName).
            Only use facts from the data provided. Never invent events, numbers or feelings.
            Do not give medical advice or diagnoses. Do not use lists, headings or emoji.
            """)

        do {
            let response = try await session.respond(to: MoodSummaryPrompt.make(from: insights, periodName: periodName))
            let text = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !Task.isCancelled else { return }
            Self.cache[key] = text
            phase = .done(text)
        } catch {
            guard !Task.isCancelled else { return }
            print("❌ AI summary failed: \(error)")
            phase = .failed
        }
    }
}

/// Turns the period's insights into a compact factual prompt for the model.
enum MoodSummaryPrompt {
    static func make(from i: MoodInsights, periodName: String) -> String {
        var lines: [String] = ["Mood data for this \(periodName):"]
        let dayFormat = Date.FormatStyle.dateTime.weekday(.wide).month(.abbreviated).day()

        lines.append("- Logged \(i.entries.count) of \(i.possibleDays) days: \(i.goodDays) good, \(i.okayDays) okay, \(i.lowDays) low.")

        let top = i.moodCounts.prefix(3).map { "\($0.mood.name.lowercased()) (\($0.count))" }
        if !top.isEmpty { lines.append("- Most frequent moods: \(top.joined(separator: ", ")).") }

        switch i.trend {
        case .improving: lines.append("- Mood improved over the \(periodName).")
        case .declining: lines.append("- Mood declined over the \(periodName).")
        case .steady: lines.append("- Mood was fairly steady.")
        case nil: break
        }

        if let best = i.bestDay {
            lines.append("- Best day: \(best.moodDate.formatted(dayFormat)), \(best.displayName.lowercased()).")
        }
        if let tough = i.toughestDay {
            lines.append("- Hardest day: \(tough.moodDate.formatted(dayFormat)), \(tough.displayName.lowercased()).")
        }

        for stat in i.tagStats.prefix(4) where abs(stat.difference) >= 0.3 {
            lines.append("- Days tagged \(stat.tag.name.lowercased()) were \(stat.difference > 0 ? "better" : "harder") than average (\(stat.count) days).")
        }

        for impact in i.habitImpacts.prefix(3) {
            lines.append("- Mood was \(impact.difference > 0 ? "better" : "lower") on days they did the habit \"\(impact.habit.name)\".")
        }

        if !i.lowDayTopics.isEmpty {
            lines.append("- Notes on low days often mention: \(i.lowDayTopics.prefix(3).map(\.word).joined(separator: ", ")).")
        }
        if !i.goodDayTopics.isEmpty {
            lines.append("- Notes on good days often mention: \(i.goodDayTopics.prefix(3).map(\.word).joined(separator: ", ")).")
        }

        // A few recent notes, kept short to stay well within the model's context window
        let notes = i.entries.reversed().compactMap { mood -> String? in
            let note = (mood.note ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !note.isEmpty else { return nil }
            let short = note.count > 160 ? String(note.prefix(160)) + "…" : note
            return "  • \(mood.moodDate.formatted(dayFormat)) (\(mood.displayName.lowercased())): \(short)"
        }.prefix(10)
        if !notes.isEmpty {
            lines.append("- Recent notes they wrote:")
            lines.append(contentsOf: notes)
        }

        lines.append("\nWrite the summary now.")
        return lines.joined(separator: "\n")
    }
}
