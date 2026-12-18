////
////  Mood.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
//
//import SwiftUI
//import SwiftData
//
//enum MoodType: String, CaseIterable, Codable {
//    case veryHappy = "veryHappy"
//    case happy = "happy"
//    case neutral = "neutral"
//    case sad = "sad"
//    case verySad = "verySad"
//    
//    var displayName: String {
//        switch self {
//        case .veryHappy: return "Very Happy"
//        case .happy: return "Happy"
//        case .neutral: return "Neutral"
//        case .sad: return "Sad"
//        case .verySad: return "Very Sad"
//        }
//    }
//    
//    var emoji: String {
//        switch self {
//        case .veryHappy: return "😄"
//        case .happy: return "😊"
//        case .neutral: return "😐"
//        case .sad: return "😔"
//        case .verySad: return "😢"
//        }
//    }
//    
//    var color: Color {
//        switch self {
//        case .veryHappy: return .green
//        case .happy: return .blue
//        case .neutral: return .gray
//        case .sad: return .orange
//        case .verySad: return .red
//        }
//    }
//}
//
//@Model
//class Mood {
//    var id: UUID
//    var moodDate: Date
//    var moodType: MoodType
//    var note: String?
//    var createdAt: Date
//    var updatedAt: Date?
//    
//    init(
//        date: Date = Date(),
//        moodType: MoodType = .neutral,
//        note: String? = nil,
//    ) {
//        self.id = UUID()
//        self.moodDate = date
//        self.moodType = moodType
//        self.note = note
//        self.createdAt = Date()
//        self.updatedAt = nil
//    }
//}
//
//
//import SwiftUI
//import SwiftData
//
//@Model // This macro does all the heavy lifting
//class EmojiItem {
//    var id: UUID
//    var symbol: String
//    var timestamp: Date
//    var title:String
//    var color: String
//    var category: String
//    init(symbol: String, timestamp: Date, title:String, color: String, category:String) {
//        self.id = UUID()
//        self.symbol = symbol
//        self.timestamp = timestamp
//        self.title = title
//        self.color = color
//        self.category = category
//    }
//    
//}
import SwiftUI
import SwiftData

@Model
class Mood {
    var id: UUID = UUID()
    var moodDate: Date = Date()
    var moodType: MoodType = MoodType.neutral
    var note: String? = ""
    var createdAt: Date = Date()
    var updatedAt: Date? = nil
    /// Raw values of `MoodTag` (what the day was about). Stored as strings so new tags never break old data.
    var tagValues: [String] = []

    // A mood the user made (see `EmojiItem`). `moodType` then holds the built-in mood with the
    // same feeling, so scores, weather and reports keep working; these hold what's shown.
    var customMoodID: UUID? = nil
    var customEmoji: String? = nil
    var customName: String? = nil
    var customColorHex: String? = nil

    var displayEmoji: String { customEmoji ?? moodType.emoji }
    var displayName: String { customName ?? moodType.name }
    var displayColor: Color { customColorHex.map { Color(hex: $0) } ?? moodType.color }

    /// Shows a custom mood (or a built-in one when `item` is nil) for this day.
    func applyCustom(_ item: EmojiItem?) {
        customMoodID = item?.id
        customEmoji = item?.symbol
        customName = item?.title
        customColorHex = item?.color
        if let item { moodType = item.baseMood }
    }
    
    /// The tags picked for this mood, in display order.
    var tags: [MoodTag] {
        get { MoodTag.allCases.filter { tagValues.contains($0.rawValue) } }
        set { tagValues = newValue.map(\.rawValue) }
    }
    
    init(
        date: Date = Date(),
        moodType: MoodType = .neutral,
        note: String? = nil,
    ) {
        self.id = UUID()
        self.moodDate = date
        self.moodType = moodType
        self.note = note
        self.createdAt = Date()
        self.updatedAt = nil
    }
}

 
/// A mood the user made: an emoji, a name, a color and a feeling. Custom moods have a
/// `category` of "custom.Positive", "custom.Neutral" or "custom.Negative".
@Model
class EmojiItem {
    var id: UUID = UUID()
    var symbol: String = ""
    var timestamp: Date = Date()
    var title: String = ""
    var color: String = ""
    var category: String = ""
    
    init(symbol: String, timestamp: Date, title: String, color: String, category: String) {
        self.symbol = symbol
        self.timestamp = timestamp
        self.title = title
        self.color = color
        self.category = category
    }
}

extension EmojiItem {
    static let customPrefix = "custom."

    var isCustomMood: Bool { category.hasPrefix(Self.customPrefix) }

    var feeling: MoodCategory {
        get { MoodCategory(rawValue: String(category.dropFirst(Self.customPrefix.count))) ?? .neutral }
        set { category = Self.customPrefix + newValue.rawValue }
    }

    /// The built-in mood with the same feeling, used for scores and reports.
    var baseMood: MoodType {
        switch feeling {
        case .positive: .happy
        case .neutral: .neutral
        case .negative: .sad
        }
    }

    var swiftUIColor: Color { Color(hex: color) }
}
