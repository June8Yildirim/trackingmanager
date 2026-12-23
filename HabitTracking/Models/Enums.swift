//
//  Enums.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//
import SwiftUI
import Foundation 

extension Calendar {
    /// The user's calendar with weeks starting on Monday, whatever the phone's region says.
    /// Use it for anything that depends on where a week begins.
    nonisolated static var app: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }
}

enum WeekDay: Int, CaseIterable, Codable {
    case sunday = 1
    case monday, tuesday, wednesday, thursday, friday, saturday

    var displayName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }

    var shortName: String {
        switch self {
        case .sunday: return "Sn"
        case .monday: return "Mn"
        case .tuesday: return "Tu"
        case .wednesday: return "Wd"
        case .thursday: return "Th"
        case .friday: return "Fr"
        case .saturday: return "St"
        }
    }
}
enum TimePeriod: String, CaseIterable {
    case week = "Week"
    case month = "Month"
    case year = "Year"
}

 
struct HabitIcon: Codable, Identifiable {
    let id: Int
    let name: String
    let icon: String
}

// Corrected Swift array initialization
struct IconAssets {
    static let icons: [HabitIcon] = [
        HabitIcon(id: 1, name: "Task", icon: "checkmark.circle.fill"),
        HabitIcon(id: 2, name: "Health", icon: "heart.fill"),
        HabitIcon(id: 3, name: "Goal", icon: "star.fill"),
        HabitIcon(id: 4, name: "Energy", icon: "bolt.fill"),
        HabitIcon(id: 5, name: "Streak", icon: "flame.fill"),
        HabitIcon(id: 6, name: "Hydration", icon: "drop.fill"),
        HabitIcon(id: 7, name: "Run", icon: "figure.run"),
        HabitIcon(id: 8, name: "Reading", icon: "book.fill"),
        HabitIcon(id: 9, name: "Walk", icon: "figure.walk"),
        HabitIcon(id: 10, name: "Stretch", icon: "figure.flexibility"),
        HabitIcon(id: 11, name: "Strength", icon: "dumbbell.fill"),
        HabitIcon(id: 12, name: "Cycling", icon: "figure.outdoor.cycle"),
        HabitIcon(id: 13, name: "Swim", icon: "figure.pool.swim"),
        HabitIcon(id: 14, name: "Yoga", icon: "figure.mind.and.body"),
        HabitIcon(id: 15, name: "Sleep", icon: "bed.double.fill"),
        HabitIcon(id: 16, name: "Meditate", icon: "leaf.fill"),
        HabitIcon(id: 17, name: "Breathe", icon: "wind"),
        HabitIcon(id: 18, name: "Journal", icon: "pencil.and.scribble"),
        HabitIcon(id: 19, name: "Gratitude", icon: "hands.sparkles.fill"),
        HabitIcon(id: 20, name: "Vegetables", icon: "carrot.fill"),
        HabitIcon(id: 21, name: "Healthy food", icon: "fork.knife"),
        HabitIcon(id: 22, name: "Vitamins", icon: "pills.fill"),
        HabitIcon(id: 23, name: "Teeth", icon: "mouth.fill"),
        HabitIcon(id: 24, name: "No sugar", icon: "birthday.cake.fill"),
        HabitIcon(id: 25, name: "Deep work", icon: "brain.head.profile"),
        HabitIcon(id: 26, name: "Plan", icon: "checklist"),
        HabitIcon(id: 27, name: "Language", icon: "character.bubble.fill"),
        HabitIcon(id: 28, name: "Study", icon: "graduationcap.fill"),
        HabitIcon(id: 29, name: "Music", icon: "music.note"),
        HabitIcon(id: 30, name: "Create", icon: "paintbrush.pointed.fill"),
        HabitIcon(id: 31, name: "Photo", icon: "camera.fill"),
        HabitIcon(id: 32, name: "Call", icon: "phone.fill"),
        HabitIcon(id: 33, name: "Friends", icon: "person.2.fill"),
        HabitIcon(id: 34, name: "Family", icon: "house.fill"),
        HabitIcon(id: 35, name: "Money", icon: "dollarsign.circle.fill"),
        HabitIcon(id: 36, name: "Screen time", icon: "iphone.slash"),
        HabitIcon(id: 37, name: "Sun", icon: "sun.max.fill"),
        HabitIcon(id: 38, name: "Clean", icon: "sparkles")
    ]

}

struct HabitColor: Codable, Identifiable {
    let id: String
    let hex: String
}

struct ColorAssets {
    static let colors: [HabitColor] = Ink.allCases.map { HabitColor(id: $0.rawValue, hex: $0.hex) }
}

enum MoodType: String, CaseIterable, Codable, Identifiable {
    case ecstatic = "ecstatic"
    case happy = "happy"
    case content = "content"
    case neutral = "neutral"
    case tired = "tired"
    case anxious = "anxious"
    case sad = "sad"
    case angry = "angry"
    case sick = "sick"
    case stressed = "stressed"
    case productive = "productive"
    case creative = "creative"
    case relaxed = "relaxed"
    case grateful = "grateful"
    case loved = "loved"
    case motivated = "motivated"
    case overwhelmed = "overwhelmed"
    case lonely = "lonely"
    case proud = "proud"
    case excited = "excited"
    case peaceful = "peaceful"

    var id: String { self.rawValue }

    var emoji: String {
        switch self {
        case .ecstatic: return "🤩"
        case .happy: return "😊"
        case .content: return "😌"
        case .neutral: return "😐"
        case .tired: return "😴"
        case .anxious: return "😰"
        case .sad: return "😢"
        case .angry: return "😠"
        case .sick: return "🤒"
        case .stressed: return "😫"
        case .productive: return "💪"
        case .creative: return "🎨"
        case .relaxed: return "😌"
        case .grateful: return "🙏"
        case .loved: return "🥰"
        case .motivated: return "🔥"
        case .overwhelmed: return "😵"
        case .lonely: return "😔"
        case .proud: return "🦁"
        case .excited: return "🤗"
        case .peaceful: return "☮️"
        }
    }

    var name: String {
        switch self {
        case .ecstatic: return "Ecstatic"
        case .happy: return "Happy"
        case .content: return "Content"
        case .neutral: return "Neutral"
        case .tired: return "Tired"
        case .anxious: return "Anxious"
        case .sad: return "Sad"
        case .angry: return "Angry"
        case .sick: return "Sick"
        case .stressed: return "Stressed"
        case .productive: return "Productive"
        case .creative: return "Creative"
        case .relaxed: return "Relaxed"
        case .grateful: return "Grateful"
        case .loved: return "Loved"
        case .motivated: return "Motivated"
        case .overwhelmed: return "Overwhelmed"
        case .lonely: return "Lonely"
        case .proud: return "Proud"
        case .excited: return "Excited"
        case .peaceful: return "Peaceful"
        }
    }

    /// Mood color on one warm-to-cool scale (sunshine → leaf → mist → dusk → rain).
    var color: Color {
        MoodInk.color(forScore: Double(score))
    }

    /// The mood as weather, so a day has a name and an icon as well as a color.
    var weather: MoodWeather { MoodWeather(score: Double(score)) }
    var weatherName: String { MoodInk.weatherName(forScore: Double(score)) }
    var weatherSymbol: String { MoodInk.weatherSymbol(forScore: Double(score)) }

    /// Mood score on a 1 (very low) … 5 (very high) scale, used by reports and charts.
    var score: Int {
        switch self {
        case .ecstatic, .excited, .loved, .proud:
            return 5
        case .happy, .grateful, .motivated, .productive, .creative, .peaceful, .content, .relaxed:
            return 4
        case .neutral:
            return 3
        case .tired, .sick, .anxious, .stressed, .lonely:
            return 2
        case .sad, .angry, .overwhelmed:
            return 1
        }
    }

    /// Emoji representing a (possibly averaged) score on the 1…5 scale.
    static func emoji(forScore score: Double) -> String {
        switch score {
        case 4.5...: return "😄"
        case 3.5..<4.5: return "😊"
        case 2.5..<3.5: return "😐"
        case 1.5..<2.5: return "😔"
        default: return "😢"
        }
    }

    /// Label for a (possibly averaged) score on the 1…5 scale.
    static func label(forScore score: Double) -> String {
        switch score {
        case 4.5...: return "Very Good"
        case 3.5..<4.5: return "Good"
        case 2.5..<3.5: return "Okay"
        case 1.5..<2.5: return "Low"
        default: return "Very Low"
        }
    }

    var category: MoodCategory {
        switch self {
        case .ecstatic, .happy, .excited, .content, .peaceful, .relaxed,
            .grateful, .loved, .proud:
            return .positive
        case .neutral, .productive, .creative, .motivated:
            return .neutral
        case .tired, .anxious, .sad, .angry, .sick, .stressed, .overwhelmed,
            .lonely:
            return .negative
        }
    }
}

enum MoodCategory: String {
    case positive = "Positive"
    case neutral = "Neutral"
    case negative = "Negative"
}

/// What a day was about, picked when logging a mood. Feeds the "What shapes your mood" report.
enum MoodTag: String, CaseIterable, Codable, Identifiable {
    case sleep, work, school, family, friends, partner, exercise, health, food, rest, hobbies, outdoors, money, travel

    var id: String { rawValue }

    var name: String {
        switch self {
        case .sleep: return "Sleep"
        case .work: return "Work"
        case .school: return "School"
        case .family: return "Family"
        case .friends: return "Friends"
        case .partner: return "Partner"
        case .exercise: return "Exercise"
        case .health: return "Health"
        case .food: return "Food"
        case .rest: return "Rest"
        case .hobbies: return "Hobbies"
        case .outdoors: return "Outdoors"
        case .money: return "Money"
        case .travel: return "Travel"
        }
    }

    var icon: String {
        switch self {
        case .sleep: return "bed.double.fill"
        case .work: return "briefcase.fill"
        case .school: return "graduationcap.fill"
        case .family: return "house.fill"
        case .friends: return "person.2.fill"
        case .partner: return "heart.fill"
        case .exercise: return "figure.run"
        case .health: return "cross.case.fill"
        case .food: return "fork.knife"
        case .rest: return "sofa.fill"
        case .hobbies: return "paintpalette.fill"
        case .outdoors: return "leaf.fill"
        case .money: return "creditcard.fill"
        case .travel: return "airplane"
        }
    }
}
