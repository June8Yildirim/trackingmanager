//
//  HabitRowView.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-04.
//


import SwiftUI
import SwiftData

struct HabitRowView: View {
    let habit: Habit
    let date: Date
    var isVisible: Bool = true
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var isRunning: Bool = false
    
    private var displayedTime: Int {
        if isRunning {
            return (habit.completedTime ?? 0) + Int(elapsedTime)
        } else {
            return habit.completedTime ?? 0
        }
    }
    
    private var isCompleted: Bool {
        HabitUtils.isCompleted(habit: habit, date: date)
    }
    
    private var isDuration: Bool {
        habit.type == .duration
    }

    /// Gets the completion record for the selected date
    private var completionForDate: HabitCompletion? {
        let calendar = Calendar.current
        return (habit.completions ?? []).first { completion in
            calendar.isDate(completion.date, inSameDayAs: date)
        }
    }

    /// Gets the current progress value for the habit on the selected date
    /// - For duration habits: uses completedTime (minutes tracked)
    /// - For other habits: uses the completion's value field
    private var currentProgressValue: Int {
        if isDuration {
            return habit.completedTime ?? 0
        } else {
            return completionForDate?.value ?? 0
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            // Icon and color
            ZStack {
                Circle()
                    .fill(habit.swiftUIColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: habit.icon)
                    .foregroundColor(habit.swiftUIColor)
                    .font(.title3)
            }
            

                // MARK: - Progress (time + heatmap)
      
                if isVisible {
                        VStack(alignment: .leading, spacing: 8) {
                        habitHeader(isVisible: isVisible)
                        progressText
                        heatmap
                    }
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        habitHeader(isVisible: isVisible)
                        HStack{
                            progressText
                            Spacer()
                            heatmap
                        }
                    }
                }
     
            Spacer()
            if isVisible{
                if !isDuration {
                    // Completion button for non-duration habits
                    Button {
                        toggleCompletion()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isCompleted ? habit.swiftUIColor : Color.textTertiary(for: colorScheme))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: isCompleted ? "checkmark" : "plus")
                                .foregroundColor(isCompleted ? .white : Color.textPrimary(for: colorScheme))
                                .font(.headline)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                } else {
                    // Duration habit controls
                    if isRunning {
                        Text(timeString(from: elapsedTime))
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(.primary)
                    }
                    
                    Button {
                        if isRunning {
                            stopTimer()
                            
                            // Convert elapsed seconds to minutes and add to completedTime
                            let elapsedMinutes = Int(elapsedTime) / 60
                            if let currentTotal = habit.completedTime {
                                habit.completedTime = currentTotal + elapsedMinutes
                            } else {
                                habit.completedTime = elapsedMinutes
                            }
                            
                            // Check if target duration is reached (compare in minutes)
                            if let completedMinutes = habit.completedTime,
                               completedMinutes >= habit.targetValue && !isCompleted {
                                toggleCompletion()
                            }
                            
                            elapsedTime = 0
                        } else {
                            startTimer()
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isCompleted ? habit.swiftUIColor : Color.textTertiary(for: colorScheme))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: isRunning ? "pause" : "play")
                                .foregroundColor(isCompleted ? .white : Color.textPrimary(for: colorScheme))
                                .font(.headline)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .opacity(isCompleted ? 0.7 : 1.0)
        .listRowBackground(Color.cardBackground(for: colorScheme))
    }
    
    private func toggleCompletion() {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!

        // For boolean habits, toggle completion on/off
        if habit.type == .boolean {
            if isCompleted {
                habit.completions?.removeAll { completion in
                    completion.date >= dayStart && completion.date < dayEnd
                }
                habit.totalCompletions = max(0, habit.totalCompletions - 1)
                habit.totalAttempts = max(0, habit.totalAttempts - 1)
                habit.updateStreak()
            } else {
                habit.completeToday(date: date)
            }
        } else if habit.type == .duration {
            // For duration habits, mark as completed when target time is reached
            if !isCompleted {
                habit.completeToday(date: date)
            }
        } else {
            // For quantifiable habits (glasses, steps, pages, etc.), increment by 1
            if let existingCompletion = completionForDate {
                // Increment existing completion value
                let newValue = existingCompletion.value + 1
                existingCompletion.value = newValue

                // Update status based on whether target is reached
                if newValue >= habit.targetValue {
                    existingCompletion.status = .completed
                    if existingCompletion.value - 1 < habit.targetValue {
                        // Just reached target, increment stats
                        habit.totalCompletions += 1
                        habit.lastCompletedDate = date
                        habit.updateStreak()
                    }
                } else {
                    existingCompletion.status = .partial
                }
            } else {
                // Create new completion with value = 1
                habit.completeToday(value: 1, date: date)
            }
        }

        try? modelContext.save()
    }
    private func snToMin(time: Int) -> String {
           let min = time / 60
           let sec = time % 60
           return String(format: "%d:%02d", min, sec)
       }
    private func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
            elapsedTime += 0.01
        }
    }
    
    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) / 60 % 60
        let seconds = Int(timeInterval) % 60
 
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private var progressText: some View {
        Group {
            if habit.type != .boolean, let unit = habit.unit {
                if isDuration {
                    // Duration habits: show time in min:sec format
                    Text(
                        "\(snToMin(time: currentProgressValue * 60)) / " +
                        "\(snToMin(time: habit.targetValue * 60))"
                    )
                    .font(.callout)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                    .frame(width: 120, alignment: .leading)
                } else {
                    // Non-duration habits (steps, pages, glasses, etc.): show value/target unit
                    Text("\(currentProgressValue)/\(habit.targetValue) \(unit)")
                        .font(.callout)
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                        .frame(minWidth: 120, alignment: .leading)
                }
            }
        }
    }
    
    private func habitHeader(isVisible: Bool = false) -> some View {
        Group{
        if isVisible {
            VStack(alignment: .leading, spacing: 10){
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    
                    Label("\(habit.currentStreak)", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            else{
                HStack{
                    Text(habit.name)
                        .font(.headline)
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    Spacer()
                    Label("\(habit.currentStreak)", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
    }

    private var heatmap: some View {
        HabitHeatmapView(habit: habit)
            .frame(width: 100)
    }

}
 

 
#Preview("Light") {
    PreviewContent()
        .environment(\.colorScheme, .light)
}

#Preview("Dark") {
    PreviewContent()
        .environment(\.colorScheme, .dark)
}

private struct PreviewContent: View {
    let habit = Habit(
        name: "Family Dinner",
        habitDescription: "Family dinner without distractions",
        category: .social,
        frequency: .weekly,
        type: .boolean,
        targetValue: 1,
        unit: nil,
        colorHex: "#EF476F",
        icon: "fork.knife",
        startDate: Date().addingTimeInterval(-90 * 24 * 60 * 60)
    )

    let habit2 = Habit(
        name: "Podcast Recording",
        habitDescription: "Record weekly podcast episode",
        category: .mindfulness,
        frequency: .weekly,
        type: .periodic,
        targetValue: 90,
        unit: "minutes",
        colorHex: "#9B5DE5",
        icon: "mic",
        startDate: Date().addingTimeInterval(-120 * 24 * 60 * 60)
    )

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 32) {
            HabitRowView(habit: habit, date: .now, isVisible: true)
            HabitRowView(habit: habit2, date: .now, isVisible: false)
        }
        .padding()
        .background(Color.cardBackground(for: colorScheme))
        .modelContainer(ModelContainer.previewContainer())
    }
}

