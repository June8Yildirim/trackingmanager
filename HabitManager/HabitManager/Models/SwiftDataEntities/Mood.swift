//
//  Mood.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftUI
import SwiftData

@Model
class Mood {
    var id: UUID
    var moodDate: Date
    var moodType: MoodType
    var note: String?
    var createdAt: Date
    var updatedAt: Date?
    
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


import SwiftUI
import SwiftData

@Model // This macro does all the heavy lifting
class EmojiItem {
    var id: UUID
    var symbol: String
    var timestamp: Date
    var title:String
    var color: String
    var category: String
    init(symbol: String, timestamp: Date, title:String, color: String, category:String) {
        self.id = UUID()
        self.symbol = symbol
        self.timestamp = timestamp
        self.title = title
        self.color = color
        self.category = category
    }
    
}
//
//  Mood.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//
//
//import SwiftUI
//import SwiftData
//
//@Model
//class Mood {
//    var id: UUID
//    var moodDate: Date
//    var note: String?
//    var createdAt: Date
//    var updatedAt: Date?
//    
//    @Relationship(deleteRule: .nullify,  inverse: \MoodType.mood)
//    var moodType: MoodType?
//    
//    init(
//        date: Date = Date(),
//        note: String? = nil
//    ) {
//        self.id = UUID()
//        self.moodDate = date
//        self.note = note
//        self.createdAt = Date()
//        self.updatedAt = nil
//        self.moodType = moodType
//    }
//}
//
// 
//@Model // This macro does all the heavy lifting
//class MoodType {
//    var id: UUID
//    var symbol: String
//    var timestamp: Date
//    var title:String
//    var color: String
//    
//    var mood: Mood?
//    @Relationship(deleteRule: .nullify, inverse: \MoodCategory.type)
//    var category: MoodCategory?
//    
//    init(symbol: String, timestamp: Date, title:String, color: String) {
//        self.id = UUID()
//        self.symbol = symbol
//        self.timestamp = timestamp
//        self.title = title
//        self.color = color
//    }
//    
//}
//
//@Model // This macro does all the heavy lifting
//class MoodCategory {
//    var id: UUID
//    var title:String
//    var color: String
//    var createdAt: Date
//    var updatedAt: Date?
//    
//    var type: MoodType?
//    init( title:String, color: String ) {
//        self.id = UUID()
//        self.title = title
//        self.color = color
//        self.createdAt = Date()
//    }
//    
//}
