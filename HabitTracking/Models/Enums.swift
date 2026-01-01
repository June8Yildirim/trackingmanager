//
//  Enums.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//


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

 
import SwiftUI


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

    var color: Color {
        switch self {
        case .ecstatic, .happy, .excited: return .yellow
        case .content, .peaceful, .relaxed: return .green
        case .neutral, .productive, .creative: return .blue
        case .tired, .sick: return .purple
        case .anxious, .stressed, .overwhelmed: return .orange
        case .sad, .lonely: return .gray
        case .angry: return .red
        case .grateful, .loved, .proud: return .pink
        case .motivated: return .red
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
