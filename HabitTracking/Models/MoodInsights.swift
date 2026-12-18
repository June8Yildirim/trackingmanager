//
//  MoodInsights.swift
//  HabitTracking
//
//  On-device analysis of mood entries and their notes.
//  Uses Apple's NaturalLanguage framework – nothing leaves the device.
//

import Foundation
import NaturalLanguage

// MARK: - Note text analysis

enum NoteAnalyzer {
    /// Sentiment of a note from -1 (negative) to +1 (positive). nil for empty / unscorable text.
    static func sentiment(of text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = trimmed

        // Average sentence-level scores weighted by length – more stable than a single paragraph score
        var weightedSum = 0.0
        var totalWeight = 0.0
        tagger.enumerateTags(in: trimmed.startIndex..<trimmed.endIndex,
                             unit: .sentence,
                             scheme: .sentimentScore,
                             options: [.omitWhitespace]) { tag, range in
            if let raw = tag?.rawValue, let score = Double(raw) {
                let weight = Double(trimmed[range].count)
                weightedSum += score * weight
                totalWeight += weight
            }
            return true
        }
        guard totalWeight > 0 else { return nil }
        return weightedSum / totalWeight
    }

    /// Converts a -1…+1 sentiment to the 1…5 mood scale so both can be plotted together.
    static func moodScale(fromSentiment sentiment: Double) -> Double {
        3 + 2 * max(-1, min(1, sentiment))
    }

    /// Meaningful topic words (lemmatised nouns, plus verbs/adjectives as fallback) in a note.
    static func topics(in text: String) -> Set<String> {
        let tagger = NLTagger(tagSchemes: [.lexicalClass, .lemma])
        tagger.string = text

        var result = Set<String>()
        tagger.enumerateTags(in: text.startIndex..<text.endIndex,
                             unit: .word,
                             scheme: .lexicalClass,
                             options: [.omitWhitespace, .omitPunctuation, .omitOther]) { tag, range in
            guard let tag, tag == .noun || tag == .verb || tag == .adjective else { return true }

            let lemma = tagger.tag(at: range.lowerBound, unit: .word, scheme: .lemma).0?.rawValue
            let word = (lemma ?? String(text[range])).lowercased()

            if word.count >= 3, !stopWords.contains(word), word.allSatisfy({ $0.isLetter }) {
                result.insert(word)
            }
            return true
        }
        return result
    }

    /// Common words that carry no topic meaning in a mood journal.
    private static let stopWords: Set<String> = [
        "be", "have", "do", "get", "go", "make", "feel", "felt", "think", "know", "want", "need",
        "say", "see", "come", "take", "try", "keep", "let", "seem", "lot", "thing", "things",
        "day", "today", "yesterday", "tomorrow", "time", "bit", "way", "kind", "much", "good",
        "bad", "great", "little", "more", "most", "other", "really", "very", "just", "also",
        "pretty", "okay", "fine", "well", "still", "even", "able", "sure", "mood", "feeling"
    ]
}

// MARK: - Report insights

struct MoodInsights {
    struct DayPoint: Identifiable {
        let date: Date
        let moodScore: Int
        let noteScore: Double?   // note sentiment mapped to 1…5
        var id: Date { date }
    }

    struct Mismatch: Identifiable {
        let mood: Mood
        let noteScore: Double
        var id: UUID { mood.id }
        /// true = picked a good mood but wrote negatively; false = the reverse
        var noteLowerThanMood: Bool { noteScore < Double(mood.moodType.score) }
    }

    struct TopicStat: Identifiable {
        let word: String
        let count: Int
        var id: String { word }
    }

    struct HabitMoodImpact: Identifiable {
        let habit: Habit
        let averageWhenDone: Double
        let averageWhenSkipped: Double
        var difference: Double { averageWhenDone - averageWhenSkipped }
        var id: UUID { habit.id }
    }

    struct MoodCount: Identifiable {
        let mood: MoodType
        let count: Int
        var id: String { mood.rawValue }
    }

    enum Trend { case improving, declining, steady }

    /// How days with a given tag compare to the period as a whole.
    struct TagStat: Identifiable {
        let tag: MoodTag
        let count: Int
        let average: Double
        /// Average on tagged days minus the period average (positive = better days)
        let difference: Double
        var id: String { tag.rawValue }
    }

    /// One mood entry per logged day, oldest first.
    let entries: [Mood]
    /// Days in the period up to today (how many days could have been logged).
    let possibleDays: Int
    let goodDays: Int    // score 4–5
    let okayDays: Int    // score 3
    let lowDays: Int     // score 1–2
    let moodCounts: [MoodCount]
    let bestDay: Mood?
    let toughestDay: Mood?
    let trend: Trend?

    let points: [DayPoint]
    let averageMood: Double?
    let averageNoteScore: Double?
    let notesCount: Int
    let mismatches: [Mismatch]
    let lowDayTopics: [TopicStat]
    let goodDayTopics: [TopicStat]
    let habitImpacts: [HabitMoodImpact]
    /// Tags used on at least 2 days, strongest effect first
    let tagStats: [TagStat]

    var hasData: Bool { !points.isEmpty }

    /// Minimum days in each group before a habit/mood comparison is shown.
    static let minimumDaysPerGroup = 2

    init(moods allMoods: [Mood], habits: [Habit], period: DateInterval, calendar: Calendar = .current) {
        // One mood per day (latest entry wins) within the period
        var byDay: [Date: Mood] = [:]
        for mood in allMoods where period.contains(mood.moodDate) {
            let day = calendar.startOfDay(for: mood.moodDate)
            if let existing = byDay[day], (existing.updatedAt ?? existing.createdAt) >= (mood.updatedAt ?? mood.createdAt) {
                continue
            }
            byDay[day] = mood
        }
        let moods = byDay.values.sorted { $0.moodDate < $1.moodDate }

        // Overview: distribution, most frequent moods, best/toughest day, trend
        self.entries = moods
        let todayEnd = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: Date())) ?? Date()
        let lastDay = min(period.end, todayEnd)
        self.possibleDays = max(1, calendar.dateComponents([.day], from: period.start, to: lastDay).day ?? 1)
        self.goodDays = moods.filter { $0.moodType.score >= 4 }.count
        self.okayDays = moods.filter { $0.moodType.score == 3 }.count
        self.lowDays = moods.filter { $0.moodType.score <= 2 }.count

        var counts: [MoodType: Int] = [:]
        moods.forEach { counts[$0.moodType, default: 0] += 1 }
        self.moodCounts = counts
            .map { MoodCount(mood: $0.key, count: $0.value) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.mood.score > $1.mood.score }

        // Ties go to the most recent day
        self.bestDay = moods.max { $0.moodType.score != $1.moodType.score ? $0.moodType.score < $1.moodType.score : $0.moodDate < $1.moodDate }
        let toughest = moods.min { $0.moodType.score != $1.moodType.score ? $0.moodType.score < $1.moodType.score : $0.moodDate > $1.moodDate }
        // Only call out a "toughest day" if it was actually below okay
        self.toughestDay = (toughest?.moodType.score ?? 3) <= 2 ? toughest : nil

        if moods.count >= 4 {
            let half = moods.count / 2
            let first = Double(moods.prefix(half).reduce(0) { $0 + $1.moodType.score }) / Double(half)
            let secondPart = moods.suffix(moods.count - half)
            let second = Double(secondPart.reduce(0) { $0 + $1.moodType.score }) / Double(secondPart.count)
            self.trend = second - first >= 0.5 ? .improving : first - second >= 0.5 ? .declining : .steady
        } else {
            self.trend = nil
        }

        // Per-entry note analysis
        var points: [DayPoint] = []
        var noteScores: [Double] = []
        var mismatches: [Mismatch] = []
        var lowCounts: [String: Int] = [:]
        var goodCounts: [String: Int] = [:]

        for mood in moods {
            let note = mood.note ?? ""
            let noteScore = NoteAnalyzer.sentiment(of: note).map { NoteAnalyzer.moodScale(fromSentiment: $0) }
            points.append(DayPoint(date: calendar.startOfDay(for: mood.moodDate),
                                   moodScore: mood.moodType.score,
                                   noteScore: noteScore))

            guard let noteScore else { continue }
            noteScores.append(noteScore)

            // A gap of 2+ points on the 1…5 scale means the words and the emoji disagree
            if abs(noteScore - Double(mood.moodType.score)) >= 2 {
                mismatches.append(Mismatch(mood: mood, noteScore: noteScore))
            }

            let topics = NoteAnalyzer.topics(in: note)
            if mood.moodType.score <= 2 {
                topics.forEach { lowCounts[$0, default: 0] += 1 }
            } else if mood.moodType.score >= 4 {
                topics.forEach { goodCounts[$0, default: 0] += 1 }
            }
        }

        self.points = points
        self.averageMood = moods.isEmpty ? nil
            : Double(moods.reduce(0) { $0 + $1.moodType.score }) / Double(moods.count)
        self.averageNoteScore = noteScores.isEmpty ? nil : noteScores.reduce(0, +) / Double(noteScores.count)
        self.notesCount = noteScores.count
        self.mismatches = mismatches.sorted { $0.mood.moodDate > $1.mood.moodDate }
        self.lowDayTopics = Self.topTopics(lowCounts, excluding: goodCounts)
        self.goodDayTopics = Self.topTopics(goodCounts, excluding: lowCounts)

        // Habit ↔ mood: average mood on scheduled days the habit was done vs. skipped
        var impacts: [HabitMoodImpact] = []
        for habit in habits where habit.status == .active && habit.frequency != .weekly {
            var done: [Int] = []
            var skipped: [Int] = []
            for mood in moods {
                let day = mood.moodDate
                guard habit.isScheduledForDate(day), calendar.startOfDay(for: habit.startDate) <= calendar.startOfDay(for: day) else { continue }
                if HabitUtils.isCompleted(habit: habit, date: day, calendar: calendar) {
                    done.append(mood.moodType.score)
                } else {
                    skipped.append(mood.moodType.score)
                }
            }
            guard done.count >= Self.minimumDaysPerGroup, skipped.count >= Self.minimumDaysPerGroup else { continue }
            let impact = HabitMoodImpact(
                habit: habit,
                averageWhenDone: Double(done.reduce(0, +)) / Double(done.count),
                averageWhenSkipped: Double(skipped.reduce(0, +)) / Double(skipped.count)
            )
            if abs(impact.difference) >= 0.3 { impacts.append(impact) }
        }
        self.habitImpacts = impacts.sorted { abs($0.difference) > abs($1.difference) }

        // Tags: average mood on days with each tag vs. the period average
        var tagScores: [MoodTag: [Int]] = [:]
        for mood in moods {
            for tag in mood.tags { tagScores[tag, default: []].append(mood.moodType.score) }
        }
        let overall = self.averageMood ?? 3
        self.tagStats = tagScores
            .filter { $0.value.count >= 2 }
            .map { tag, scores in
                let average = Double(scores.reduce(0, +)) / Double(scores.count)
                return TagStat(tag: tag, count: scores.count, average: average, difference: average - overall)
            }
            .sorted { abs($0.difference) != abs($1.difference) ? abs($0.difference) > abs($1.difference) : $0.count > $1.count }
    }

    /// Words mentioned at least twice, more often in this group than in the opposite one.
    private static func topTopics(_ counts: [String: Int], excluding other: [String: Int], limit: Int = 5) -> [TopicStat] {
        counts
            .filter { $0.value >= 2 && $0.value > other[$0.key, default: 0] }
            .sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
            .prefix(limit)
            .map { TopicStat(word: $0.key, count: $0.value) }
    }
}
