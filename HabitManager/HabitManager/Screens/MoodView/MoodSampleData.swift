//
//  MoodSampleData.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//
import SwiftUI
import SwiftData


// MARK: - Sample Mood Data Generator
class MoodSampleData {
    static func generateSampleMoodEntries() -> [Mood] {
        let calendar = Calendar.current
        let today = Date()
        var entries: [Mood] = []

        // Generate moods for the last 60 days
        for dayOffset in 0..<60 {
            guard
                let date = calendar.date(
                    byAdding: .day,
                    value: -dayOffset,
                    to: today
                )
            else { continue }

            // Vary moods based on day of week and random factors
            let dayOfWeek = calendar.component(.weekday, from: date)
            let isWeekend = dayOfWeek == 1 || dayOfWeek == 7  // Sunday or Saturday
            let randomFactor = Int.random(in: 1...10)

            let moodType = generateMoodForDate(
                date,
                dayOfWeek: dayOfWeek,
                isWeekend: isWeekend,
                randomFactor: randomFactor
            )
            let note = generateNoteForMood(moodType, date: date)

            let entry = Mood(date: date, moodType: moodType, note: note)
            entries.append(entry)
        }

        return entries.sorted { $0.moodDate > $1.moodDate }  // Sort by most recent first
    }

    private static func generateMoodForDate(
        _ date: Date,
        dayOfWeek: Int,
        isWeekend: Bool,
        randomFactor: Int
    ) -> MoodType {
        // Mood patterns based on day of week
        switch dayOfWeek {
        case 2:  // Monday
            return randomFactor <= 3
                ? .tired : (randomFactor <= 6 ? .neutral : .motivated)
        case 3, 4:  // Tuesday, Wednesday
            return randomFactor <= 4
                ? .productive : (randomFactor <= 7 ? .happy : .content)
        case 5:  // Thursday
            return randomFactor <= 3
                ? .tired : (randomFactor <= 6 ? .productive : .excited)
        case 6:  // Friday
            return randomFactor <= 5
                ? .happy : (randomFactor <= 8 ? .excited : .productive)
        case 1, 7:  // Weekend
            return isWeekend ? generateWeekendMood(randomFactor) : .neutral
        default:
            return .neutral
        }
    }

    private static func generateWeekendMood(_ randomFactor: Int) -> MoodType {
        let weekendMoods: [MoodType] = [
            .relaxed, .happy, .content, .peaceful, .excited, .creative, .loved,
        ]
        return weekendMoods.randomElement() ?? .relaxed
    }

    private static func generateNoteForMood(_ mood: MoodType, date: Date)
        -> String?
    {
        let calendar = Calendar.current
        let notes: [MoodType: [String]] = [
            .ecstatic: [
                "Amazing day!", "Everything went perfectly!", "Best day ever!",
            ],
            .happy: ["Good workout", "Productive day", "Nice weather today"],
            .content: ["Peaceful day", "Everything is calm", "Good balance"],
            .neutral: ["Regular day", "Nothing special", "Just another day"],
            .tired: ["Long day at work", "Need more sleep", "Exhausted"],
            .anxious: [
                "Stressed about deadlines", "Feeling overwhelmed",
                "Too much to do",
            ],
            .sad: ["Missed my goals", "Feeling down", "Could be better"],
            .angry: [
                "Frustrated with progress", "Things didn't go well", "Annoyed",
            ],
            .sick: ["Not feeling well", "Under the weather", "Need rest"],
            .stressed: [
                "Too many deadlines", "Pressure building up", "Need to relax",
            ],
            .productive: [
                "Got a lot done!", "Completed all tasks", "Very efficient day",
            ],
            .creative: ["Great ideas today", "Inspired work", "Creative flow"],
            .relaxed: ["Chilled day", "Took it easy", "Good rest"],
            .grateful: [
                "Thankful for progress", "Appreciate the journey",
                "Grateful day",
            ],
            .loved: [
                "Time with family", "Good connections", "Feeling supported",
            ],
            .motivated: [
                "Ready to crush goals!", "Feeling driven",
                "Motivated to succeed",
            ],
            .overwhelmed: [
                "Too much on my plate", "Need to prioritize", "Feeling swamped",
            ],
            .lonely: [
                "Missed social time", "Working alone", "Could use company",
            ],
            .proud: [
                "Achieved a milestone!", "Proud of my progress",
                "Great accomplishment",
            ],
            .excited: [
                "New opportunities!", "Looking forward to tomorrow",
                "Exciting plans",
            ],
            .peaceful: ["Calm and centered", "Inner peace", "Tranquil day"],
        ]

        // 30% chance of no note
        if Int.random(in: 1...10) <= 3 {
            return nil
        }

        return notes[mood]?.randomElement()
    }
}

// MARK: - Predefined Sample Mood Data
//let sampleMoodEntries: [Mood] = [
//    // Current Week (Most Recent)
//    Mood(
//        date: Calendar.current.date(byAdding: .hour, value: -2, to: Date())!,
//        mood: .productive,
//        note: "Finished all tasks for the day!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
//        mood: .happy,
//        note: "Great workout session"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
//        mood: .tired,
//        note: "Long day at work"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
//        mood: .stressed,
//        note: "Too many deadlines piling up"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -4, to: Date())!,
//        mood: .excited,
//        note: "Weekend plans coming up!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
//        mood: .productive,
//        note: "Completed project milestone"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -6, to: Date())!,
//        mood: .relaxed,
//        note: "Nice relaxing Sunday"
//    ),
//
//    // Previous Week
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
//        mood: .happy,
//        note: "Good start to the week"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -8, to: Date())!,
//        mood: .creative,
//        note: "Great ideas flowing"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -9, to: Date())!,
//        mood: .neutral,
//        note: "Regular work day"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
//        mood: .anxious,
//        note: "Presentation tomorrow"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -11, to: Date())!,
//        mood: .proud,
//        note: "Nailed the presentation!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -12, to: Date())!,
//        mood: .excited,
//        note: "Friday feeling!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -13, to: Date())!,
//        mood: .loved,
//        note: "Family time"
//    ),
//
//    // Two Weeks Ago
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
//        mood: .sick,
//        note: "Not feeling well today"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -15, to: Date())!,
//        mood: .sick,
//        note: "Still under the weather"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -16, to: Date())!,
//        mood: .tired,
//        note: "Recovering slowly"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -17, to: Date())!,
//        mood: .content,
//        note: "Feeling better now"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -18, to: Date())!,
//        mood: .productive,
//        note: "Back on track"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -19, to: Date())!,
//        mood: .happy,
//        note: "Good progress made"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -20, to: Date())!,
//        mood: .grateful,
//        note: "Thankful for health"
//    ),
//
//    // Three Weeks Ago
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -21, to: Date())!,
//        mood: .motivated,
//        note: "New week, new goals!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -22, to: Date())!,
//        mood: .overwhelmed,
//        note: "Too much to handle"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -23, to: Date())!,
//        mood: .stressed,
//        note: "Need to prioritize"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -24, to: Date())!,
//        mood: .peaceful,
//        note: "Took a mental health day"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -25, to: Date())!,
//        mood: .content,
//        note: "Better balance today"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -26, to: Date())!,
//        mood: .excited,
//        note: "Weekend plans!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -27, to: Date())!,
//        mood: .happy,
//        note: "Great day outdoors"
//    ),
//
//    // One Month Ago
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -30, to: Date())!,
//        mood: .sad,
//        note: "Missed some goals"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -31, to: Date())!,
//        mood: .angry,
//        note: "Frustrated with progress"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -32, to: Date())!,
//        mood: .motivated,
//        note: "New determination!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -33, to: Date())!,
//        mood: .productive,
//        note: "Back on the grind"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -34, to: Date())!,
//        mood: .happy,
//        note: "Seeing progress"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -35, to: Date())!,
//        mood: .proud,
//        note: "Achieved a milestone!"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -36, to: Date())!,
//        mood: .ecstatic,
//        note: "Best day this month!"
//    ),
//
//    // Mixed moods for variety
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -40, to: Date())!,
//        mood: .creative,
//        note: "Great ideas for new project"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -42, to: Date())!,
//        mood: .lonely,
//        note: "Working from home too much"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -45, to: Date())!,
//        mood: .grateful,
//        note: "Thankful for small wins"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -48, to: Date())!,
//        mood: .neutral,
//        note: nil
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -50, to: Date())!,
//        mood: .relaxed,
//        note: "Well-deserved break"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -55, to: Date())!,
//        mood: .overwhelmed,
//        note: "Too many commitments"
//    ),
//
//    Mood(
//        date: Calendar.current.date(byAdding: .day, value: -58, to: Date())!,
//        mood: .peaceful,
//        note: "Found my center again"
//    ),
//]
extension MoodType {
    var sampleNotes: [String] {
        switch self {
        case .ecstatic:
            return [
                "Amazing day!", "Everything went perfectly!", "Best day ever!",
            ]
        case .happy:
            return ["Good workout", "Productive day", "Nice weather today"]
        case .content:
            return ["Peaceful day", "Everything is calm", "Good balance"]
        case .neutral:
            return ["Regular day", "Nothing special", "Just another day"]
        case .tired:
            return ["Long day at work", "Need more sleep", "Exhausted"]
        case .anxious:
            return [
                "Stressed about deadlines", "Feeling overwhelmed",
                "Too much to do",
            ]
        case .sad:
            return ["Missed my goals", "Feeling down", "Could be better"]
        case .angry:
            return [
                "Frustrated with progress", "Things didn't go well", "Annoyed",
            ]
        case .sick:
            return ["Not feeling well", "Under the weather", "Need rest"]
        case .stressed:
            return [
                "Too many deadlines", "Pressure building up", "Need to relax",
            ]
        case .productive:
            return [
                "Got a lot done!", "Completed all tasks", "Very efficient day",
            ]
        case .creative:
            return ["Great ideas today", "Inspired work", "Creative flow"]
        case .relaxed: return ["Chilled day", "Took it easy", "Good rest"]
        case .grateful:
            return [
                "Thankful for progress", "Appreciate the journey",
                "Grateful day",
            ]
        case .loved:
            return [
                "Time with family", "Good connections", "Feeling supported",
            ]
        case .motivated:
            return [
                "Ready to crush goals!", "Feeling driven",
                "Motivated to succeed",
            ]
        case .overwhelmed:
            return [
                "Too much on my plate", "Need to prioritize", "Feeling swamped",
            ]
        case .lonely:
            return ["Missed social time", "Working alone", "Could use company"]
        case .proud:
            return [
                "Achieved a milestone!", "Proud of my progress",
                "Great accomplishment",
            ]
        case .excited:
            return [
                "New opportunities!", "Looking forward to tomorrow",
                "Exciting plans",
            ]
        case .peaceful:
            return ["Calm and centered", "Inner peace", "Tranquil day"]
        }
    }
}

// Usage:
let randomNote = MoodType.happy.sampleNotes.randomElement()
// MARK: - Usage Examples

//// Or generate random sample data
//let randomMoodEntries = MoodSampleData.generateSampleMoodEntries()
//moodTracker.entries = randomMoodEntries
//
//// Get monthly stats
//let stats = moodTracker.getMonthlyMoodStats()
//print("This month: \(stats.positive) positive, \(stats.neutral) neutral, \(stats.negative) negative moods")
//
//// Get streaks
//let streaks = moodTracker.getMoodStreaks()
//print("Current streak: \(streaks.currentStreak) days")
//print("Longest streak: \(streaks.longestStreak) days")
//
//// Get specific month
//let lastMonth = Calendar.current.date(byAdding: .month, value: -1, to: Date())!
//let lastMonthMoods = moodTracker.getMonthlyMoods(month: lastMonth)
//print("Last month entries: \(lastMonthMoods.count)")
