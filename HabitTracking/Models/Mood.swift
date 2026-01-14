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
