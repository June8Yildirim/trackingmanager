//
//  Stats.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-24.
//

import SwiftUI
import SwiftData

struct MoodView: View {
    @Environment(MoodTracker.self) private var moodTracker
    @Environment(\.colorScheme) private var colorScheme
    @State private var isAddMoodVisible: Bool = false
    
    var body: some View {
        NavigationView {
            
               
            ZStack{
                Color.backgroundPrimary(for: colorScheme).ignoresSafeArea()
                ScrollView {
                    VStack {
                        Text("How are you feeling today?")
                            .font(.title2)
                            .padding()
                        MonthlyMoodCalendarView()
                        
                       
                    }
                }
                .navigationTitle("Daily Mood")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            isAddMoodVisible.toggle()
                            // Add your action code here
                            print("Plus button tapped")
                        }) {
                            Image(systemName: "plus.square")
                        }
                    }
                }
                .sheet(isPresented: $isAddMoodVisible) {
                    MoodPickerView(  )
                    
                }
            }
        }
    }
    
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)
    MoodView()
        .environment(MoodTracker())
        .environment(Toaster())
        .environment(Theme())
        .modelContainer(container)
        .preferredColorScheme(.dark)
}

// MARK: - Mood Tracking Models
struct MoodEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mood: MoodType
    let note: String?
    
    init(id: UUID = UUID(), date: Date = Date(), mood: MoodType, note: String? = nil) {
        self.id = id
        self.date = date
        self.mood = mood
        self.note = note
    }
}

enum MoodType: String, CaseIterable, Codable, Identifiable {
    case ecstatic = "ecstatic"
    case happy = "happy"
case     content = "content"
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
        case .ecstatic, .happy, .excited, .content, .peaceful, .relaxed, .grateful, .loved, .proud:
            return .positive
        case .neutral, .productive, .creative, .motivated:
            return .neutral
        case .tired, .anxious, .sad, .angry, .sick, .stressed, .overwhelmed, .lonely:
            return .negative
        }
    }
}

enum MoodCategory: String {
    case positive = "Positive"
    case neutral = "Neutral"
    case negative = "Negative"
}

// MARK: - Predefined Mood Groups for Easy Selection
extension MoodType {
    static var basicMoods: [MoodType] {
        [.happy, .neutral, .sad, .angry, .tired, .anxious]
    }
    
    static var positiveMoods: [MoodType] {
        [.ecstatic, .happy, .content, .relaxed, .grateful, .loved, .proud, .excited, .peaceful]
    }
    
    static var negativeMoods: [MoodType] {
        [.tired, .anxious, .sad, .angry, .sick, .stressed, .overwhelmed, .lonely]
    }
    
    static var productiveMoods: [MoodType] {
        [.productive, .creative, .motivated]
    }
}



// MARK: - SwiftUI View for Mood Selection
struct MoodPickerView: View {
    @Environment(MoodTracker.self) private var moodTracker
    @State private var selectedMood: MoodType?
    @State private var noteText: String = ""
    let moods: [MoodType] = MoodType.allCases
    let columns = Array(repeating: GridItem(.flexible()), count: 4)
    
    var body: some View {
        VStack{
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(moods) { mood in
                    Button(action: {
                        selectedMood = mood
                    }) {
                        VStack {
                            Text(mood.emoji)
                                .font(.system(size: 32))
                            Text(mood.name)
                                .font(.caption)
                                .foregroundColor(.primary)
                        }
                        .frame(width: 80, height: 80)
                        .background(selectedMood == mood ? mood.color.opacity(0.3) : Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(selectedMood == mood ? mood.color : Color.clear, lineWidth: 2)
                        )
                    }
                }
               
               
            }
            .padding()
            TextField("Add a note (optional)", text: $noteText)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding()
            
            Button("Save Mood") {
                if let mood = selectedMood {
                    moodTracker.addMood(mood, note: noteText.isEmpty ? nil : noteText)
                    selectedMood = nil
                    noteText = ""
                }
            } .disabled(selectedMood == nil)
                .padding()
        }
    }
}

 
 
// MARK: - Monthly Mood Data Extension
extension MoodTracker {
    func getMonthlyMoods(month: Date = Date()) -> [Date: MoodEntry] {
        let calendar = Calendar.current
        let monthStart = month.startOfMonth
        let monthEnd = month.endOfMonth
        
        var monthlyMoods: [Date: MoodEntry] = [:]
        
        for entry in entries {
            if entry.date >= monthStart && entry.date <= monthEnd {
                let dayStart = calendar.startOfDay(for: entry.date)
                monthlyMoods[dayStart] = entry
            }
        }
        
        return monthlyMoods
    }
    
    func getMonthlyMoodStats(month: Date = Date()) -> (positive: Int, neutral: Int, negative: Int, total: Int) {
        let monthlyMoods = getMonthlyMoods(month: month)
        var positive = 0, neutral = 0, negative = 0
        
        for (_, entry) in monthlyMoods {
            switch entry.mood.category {
            case .positive: positive += 1
            case .neutral: neutral += 1
            case .negative: negative += 1
            }
        }
        
        return (positive, neutral, negative, monthlyMoods.count)
    }
    
    func getMonthlyMoodCalendar(month: Date = Date()) -> [DailyMoodCalendar] {
        let calendar = Calendar.current
        let monthStart = month.startOfMonth
        let monthEnd = month.endOfMonth
        
        var currentDate = monthStart
        var monthlyCalendar: [DailyMoodCalendar] = []
        
        while currentDate <= monthEnd {
            let dayStart = calendar.startOfDay(for: currentDate)
            let moodEntry = entries.first { calendar.isDate($0.date, inSameDayAs: currentDate) }
            
            let dayCalendar = DailyMoodCalendar(
                date: currentDate,
                mood: moodEntry?.mood,
                note: moodEntry?.note
            )
            
            monthlyCalendar.append(dayCalendar)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return monthlyCalendar
    }
    
    func getMoodStreaks() -> (currentStreak: Int, longestStreak: Int) {
        let calendar = Calendar.current
        let sortedEntries = entries.sorted { $0.date < $1.date }
        
        var currentStreak = 0
        var longestStreak = 0
        var tempStreak = 0
        var previousDate: Date?
        
        for entry in sortedEntries {
            let entryDate = calendar.startOfDay(for: entry.date)
            
            if let prevDate = previousDate {
                let daysDifference = calendar.dateComponents([.day], from: prevDate, to: entryDate).day ?? 0
                
                if daysDifference == 1 {
                    // Consecutive day
                    tempStreak += 1
                } else if daysDifference > 1 {
                    // Streak broken
                    longestStreak = max(longestStreak, tempStreak)
                    tempStreak = 1
                }
            } else {
                tempStreak = 1
            }
            
            previousDate = entryDate
        }
        
        longestStreak = max(longestStreak, tempStreak)
        
        // Check current streak (from today backwards)
        let today = calendar.startOfDay(for: Date())
        var checkDate = today
        currentStreak = 0
        
        while true {
            let hasEntry = entries.contains { calendar.isDate($0.date, inSameDayAs: checkDate) }
            if hasEntry {
                currentStreak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else {
                break
            }
        }
        
        return (currentStreak, longestStreak)
    }
}

// MARK: - Monthly Calendar Model
struct DailyMoodCalendar: Identifiable {
    let id = UUID()
    let date: Date
    let mood: MoodType?
    let note: String?
    
    var dayOfMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var hasMood: Bool {
        mood != nil
    }
}

// MARK: - Date Extensions for Month Navigation
extension Date {
    func startOfMonth(using calendar: Calendar = .current) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: self))!
    }
    
    func endOfMonth(using calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: DateComponents(month: 1, day: -1), to: self.startOfMonth())!
    }
    
    func previousMonth() -> Date {
        Calendar.current.date(byAdding: .month, value: -1, to: self)!
    }
    
    func nextMonth() -> Date {
        Calendar.current.date(byAdding: .month, value: 1, to: self)!
    }
    
    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: self)
    }
}

// MARK: - SwiftUI View for Monthly Mood Calendar
struct MonthlyMoodCalendarView: View {
    @Environment(MoodTracker.self) private var moodTracker
    @State private var currentMonth: Date = Date()
    
    var body: some View {
        VStack {
            // Month Navigation
            HStack {
                Button(action: { currentMonth = currentMonth.previousMonth() }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                }
                
                Text(currentMonth.monthYearString)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                
                Button(action: { currentMonth = currentMonth.nextMonth() }) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                }
            }
            .padding()
            
            // Month Stats
            let stats = moodTracker.getMonthlyMoodStats(month: currentMonth)
            HStack {
                StatView(count: stats.positive, label: "Positive", color: .green)
                StatView(count: stats.neutral, label: "Neutral", color: .blue)
                StatView(count: stats.negative, label: "Negative", color: .red)
                StatView(count: stats.total, label: "Total", color: .gray)
            }
            .padding(.horizontal)
            
            // Calendar Grid
            let monthlyCalendar = moodTracker.getMonthlyMoodCalendar(month: currentMonth)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                // Weekday headers
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }
                
                // Calendar days
                ForEach(monthlyCalendar) { day in
                    DayMoodCell(day: day)
                }
            }
            .padding()
            
            // Streak Info
            let streaks = moodTracker.getMoodStreaks()
            HStack {
                StreakView(count: streaks.currentStreak, label: "Current Streak")
                StreakView(count: streaks.longestStreak, label: "Longest Streak")
            }
            .padding()
        }
        .onAppear {
                        // Load sample data
                        moodTracker.entries = MoodSampleData.generateSampleMoodEntries()
                    }
    }
}

struct DayMoodCell: View {
    let day: DailyMoodCalendar
    
    var body: some View {
        VStack(spacing: 2) {
            Text(day.dayOfMonth)
                .font(.caption)
                .foregroundColor(day.isToday ? .white : .primary)
            
            if let mood = day.mood {
                Text(mood.emoji)
                    .font(.system(size: 16))
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 16, height: 16)
            }
        }
        .frame(width: 40, height: 40)
        .background(day.isToday ? Color.blue : Color.clear)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(day.mood?.color ?? .clear, lineWidth: day.hasMood ? 2 : 0)
        )
    }
}

struct StatView: View {
    let count: Int
    let label: String
    let color: Color
    
    var body: some View {
        VStack {
            Text("\(count)")
                .font(.headline)
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct StreakView: View {
    let count: Int
    let label: String
    
    var body: some View {
        VStack {
            Text("🔥 \(count)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.orange)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Sample Mood Data Generator
class MoodSampleData {
    static func generateSampleMoodEntries() -> [MoodEntry] {
        let calendar = Calendar.current
        let today = Date()
        var entries: [MoodEntry] = []
        
        // Generate moods for the last 60 days
        for dayOffset in 0..<60 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
            
            // Vary moods based on day of week and random factors
            let dayOfWeek = calendar.component(.weekday, from: date)
            let isWeekend = dayOfWeek == 1 || dayOfWeek == 7 // Sunday or Saturday
            let randomFactor = Int.random(in: 1...10)
            
            let mood = generateMoodForDate(date, dayOfWeek: dayOfWeek, isWeekend: isWeekend, randomFactor: randomFactor)
            let note = generateNoteForMood(mood, date: date)
            
            let entry = MoodEntry(date: date, mood: mood, note: note)
            entries.append(entry)
        }
        
        return entries.sorted { $0.date > $1.date } // Sort by most recent first
    }
    
    private static func generateMoodForDate(_ date: Date, dayOfWeek: Int, isWeekend: Bool, randomFactor: Int) -> MoodType {
        // Mood patterns based on day of week
        switch dayOfWeek {
        case 2: // Monday
            return randomFactor <= 3 ? .tired : (randomFactor <= 6 ? .neutral : .motivated)
        case 3, 4: // Tuesday, Wednesday
            return randomFactor <= 4 ? .productive : (randomFactor <= 7 ? .happy : .content)
        case 5: // Thursday
            return randomFactor <= 3 ? .tired : (randomFactor <= 6 ? .productive : .excited)
        case 6: // Friday
            return randomFactor <= 5 ? .happy : (randomFactor <= 8 ? .excited : .productive)
        case 1, 7: // Weekend
            return isWeekend ? generateWeekendMood(randomFactor) : .neutral
        default:
            return .neutral
        }
    }
    
    private static func generateWeekendMood(_ randomFactor: Int) -> MoodType {
        let weekendMoods: [MoodType] = [.relaxed, .happy, .content, .peaceful, .excited, .creative, .loved]
        return weekendMoods.randomElement() ?? .relaxed
    }
    
    private static func generateNoteForMood(_ mood: MoodType, date: Date) -> String? {
        let calendar = Calendar.current
        let notes:[MoodType:[String]] = [
            .ecstatic: ["Amazing day!", "Everything went perfectly!", "Best day ever!"],
            .happy: ["Good workout", "Productive day", "Nice weather today"],
            .content: ["Peaceful day", "Everything is calm", "Good balance"],
            .neutral: ["Regular day", "Nothing special", "Just another day"],
            .tired: ["Long day at work", "Need more sleep", "Exhausted"],
            .anxious: ["Stressed about deadlines", "Feeling overwhelmed", "Too much to do"],
            .sad: ["Missed my goals", "Feeling down", "Could be better"],
            .angry: ["Frustrated with progress", "Things didn't go well", "Annoyed"],
            .sick: ["Not feeling well", "Under the weather", "Need rest"],
            .stressed: ["Too many deadlines", "Pressure building up", "Need to relax"],
            .productive: ["Got a lot done!", "Completed all tasks", "Very efficient day"],
            .creative: ["Great ideas today", "Inspired work", "Creative flow"],
            .relaxed: ["Chilled day", "Took it easy", "Good rest"],
            .grateful: ["Thankful for progress", "Appreciate the journey", "Grateful day"],
            .loved: ["Time with family", "Good connections", "Feeling supported"],
            .motivated: ["Ready to crush goals!", "Feeling driven", "Motivated to succeed"],
            .overwhelmed: ["Too much on my plate", "Need to prioritize", "Feeling swamped"],
            .lonely: ["Missed social time", "Working alone", "Could use company"],
            .proud: ["Achieved a milestone!", "Proud of my progress", "Great accomplishment"],
            .excited: ["New opportunities!", "Looking forward to tomorrow", "Exciting plans"],
            .peaceful: ["Calm and centered", "Inner peace", "Tranquil day"]
        ]
        
        // 30% chance of no note
        if Int.random(in: 1...10) <= 3 {
            return nil
        }
        
        return notes[mood]?.randomElement()
    }
}

// MARK: - Predefined Sample Mood Data
let sampleMoodEntries: [MoodEntry] = [
    // Current Week (Most Recent)
    MoodEntry(date: Calendar.current.date(byAdding: .hour, value: -2, to: Date())!,
             mood: .productive,
             note: "Finished all tasks for the day!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
             mood: .happy,
             note: "Great workout session"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
             mood: .tired,
             note: "Long day at work"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
             mood: .stressed,
             note: "Too many deadlines piling up"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -4, to: Date())!,
             mood: .excited,
             note: "Weekend plans coming up!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
             mood: .productive,
             note: "Completed project milestone"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -6, to: Date())!,
             mood: .relaxed,
             note: "Nice relaxing Sunday"),
    
    // Previous Week
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
             mood: .happy,
             note: "Good start to the week"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -8, to: Date())!,
             mood: .creative,
             note: "Great ideas flowing"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -9, to: Date())!,
             mood: .neutral,
             note: "Regular work day"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
             mood: .anxious,
             note: "Presentation tomorrow"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -11, to: Date())!,
             mood: .proud,
             note: "Nailed the presentation!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -12, to: Date())!,
             mood: .excited,
             note: "Friday feeling!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -13, to: Date())!,
             mood: .loved,
             note: "Family time"),
    
    // Two Weeks Ago
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -14, to: Date())!,
             mood: .sick,
             note: "Not feeling well today"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -15, to: Date())!,
             mood: .sick,
             note: "Still under the weather"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -16, to: Date())!,
             mood: .tired,
             note: "Recovering slowly"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -17, to: Date())!,
             mood: .content,
             note: "Feeling better now"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -18, to: Date())!,
             mood: .productive,
             note: "Back on track"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -19, to: Date())!,
             mood: .happy,
             note: "Good progress made"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -20, to: Date())!,
             mood: .grateful,
             note: "Thankful for health"),
    
    // Three Weeks Ago
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -21, to: Date())!,
             mood: .motivated,
             note: "New week, new goals!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -22, to: Date())!,
             mood: .overwhelmed,
             note: "Too much to handle"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -23, to: Date())!,
             mood: .stressed,
             note: "Need to prioritize"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -24, to: Date())!,
             mood: .peaceful,
             note: "Took a mental health day"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -25, to: Date())!,
             mood: .content,
             note: "Better balance today"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -26, to: Date())!,
             mood: .excited,
             note: "Weekend plans!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -27, to: Date())!,
             mood: .happy,
             note: "Great day outdoors"),
    
    // One Month Ago
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -30, to: Date())!,
             mood: .sad,
             note: "Missed some goals"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -31, to: Date())!,
             mood: .angry,
             note: "Frustrated with progress"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -32, to: Date())!,
             mood: .motivated,
             note: "New determination!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -33, to: Date())!,
             mood: .productive,
             note: "Back on the grind"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -34, to: Date())!,
             mood: .happy,
             note: "Seeing progress"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -35, to: Date())!,
             mood: .proud,
             note: "Achieved a milestone!"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -36, to: Date())!,
             mood: .ecstatic,
             note: "Best day this month!"),
    
    // Mixed moods for variety
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -40, to: Date())!,
             mood: .creative,
             note: "Great ideas for new project"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -42, to: Date())!,
             mood: .lonely,
             note: "Working from home too much"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -45, to: Date())!,
             mood: .grateful,
             note: "Thankful for small wins"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -48, to: Date())!,
             mood: .neutral,
             note: nil),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -50, to: Date())!,
             mood: .relaxed,
             note: "Well-deserved break"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -55, to: Date())!,
             mood: .overwhelmed,
             note: "Too many commitments"),
    
    MoodEntry(date: Calendar.current.date(byAdding: .day, value: -58, to: Date())!,
             mood: .peaceful,
             note: "Found my center again")
]
extension MoodType {
    var sampleNotes: [String] {
        switch self {
        case .ecstatic: return ["Amazing day!", "Everything went perfectly!", "Best day ever!"]
        case .happy: return ["Good workout", "Productive day", "Nice weather today"]
        case .content: return ["Peaceful day", "Everything is calm", "Good balance"]
        case .neutral: return ["Regular day", "Nothing special", "Just another day"]
        case .tired: return ["Long day at work", "Need more sleep", "Exhausted"]
        case .anxious: return ["Stressed about deadlines", "Feeling overwhelmed", "Too much to do"]
        case .sad: return ["Missed my goals", "Feeling down", "Could be better"]
        case .angry: return ["Frustrated with progress", "Things didn't go well", "Annoyed"]
        case .sick: return ["Not feeling well", "Under the weather", "Need rest"]
        case .stressed: return ["Too many deadlines", "Pressure building up", "Need to relax"]
        case .productive: return ["Got a lot done!", "Completed all tasks", "Very efficient day"]
        case .creative: return ["Great ideas today", "Inspired work", "Creative flow"]
        case .relaxed: return ["Chilled day", "Took it easy", "Good rest"]
        case .grateful: return ["Thankful for progress", "Appreciate the journey", "Grateful day"]
        case .loved: return ["Time with family", "Good connections", "Feeling supported"]
        case .motivated: return ["Ready to crush goals!", "Feeling driven", "Motivated to succeed"]
        case .overwhelmed: return ["Too much on my plate", "Need to prioritize", "Feeling swamped"]
        case .lonely: return ["Missed social time", "Working alone", "Could use company"]
        case .proud: return ["Achieved a milestone!", "Proud of my progress", "Great accomplishment"]
        case .excited: return ["New opportunities!", "Looking forward to tomorrow", "Exciting plans"]
        case .peaceful: return ["Calm and centered", "Inner peace", "Tranquil day"]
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
