//
//  RepositoryHabitCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI
import SwiftData

struct RepositoryHabitCard: View {
    let habit: Habit
    let period: ReportScreen.TimePeriod
    let colorScheme: ColorScheme
    
    @State private var cachedGrid: [Bool] = []
    @State private var cachedStats: (completed: Int, expected: Int, rate: Double) = (0, 0, 0)
    @State private var cacheKey: String = ""
    
    private var periodInterval: DateInterval {
        let calendar = Calendar.current
        let now = Date()
        
        switch period {
        case .month:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        case .year:
            return calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
        default:
            return calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
        }
    }
    
    private var completionStats: (completed: Int, expected: Int, rate: Double) {
        let newKey = "\(habit.id)-\(period.rawValue)-\((habit.completions ?? []).count)"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedStats
    }
    
    private var completionGrid: [Bool] {
        let newKey = "\(habit.id)-\(period.rawValue)-\((habit.completions ?? []).count)"
        if newKey != cacheKey {
            updateCache()
        }
        return cachedGrid
    }
    
    private func updateCache() {
        let calendar = Calendar.current
        let period = periodInterval
        let expected = habit.getExpectedCompletions(for: period)
        let completed = (habit.completions ?? []).filter { completion in
            period.contains(completion.date) && completion.status == .completed
        }.count
        
        let rate = expected > 0 ? Double(completed) / Double(expected) : 0.0
        cachedStats = (completed, expected, rate)
        
        // Optimize grid computation by pre-filtering completions
        let relevantCompletions = (habit.completions ?? []).filter { completion in
            completion.status == .completed
        }
        let completionDates = Set(relevantCompletions.map { calendar.startOfDay(for: $0.date) })
        
        if self.period == .month {
            var grid: [Bool] = []
            let now = Date()
            
            for dayOffset in -29...0 {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: now) {
                    let dayStart = calendar.startOfDay(for: date)
                    let hasCompletion = completionDates.contains(dayStart)
                    grid.append(hasCompletion)
                }
            }
            cachedGrid = grid
        } else if self.period == .year {
            var grid: [Bool] = []
            let now = Date()
            let yearStart = calendar.dateInterval(of: .year, for: now)?.start ?? now
            var currentDate = yearStart
            
            while currentDate <= now {
                let weekStart = calendar.startOfDay(for: currentDate)
                let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
                
                // Check if any completion exists in this week
                let hasCompletion = completionDates.contains { completionDate in
                    completionDate >= weekStart && completionDate < weekEnd
                }
                
                grid.append(hasCompletion)
                currentDate = calendar.date(byAdding: .day, value: 7, to: currentDate) ?? currentDate
            }
            cachedGrid = grid
        } else {
            cachedGrid = []
        }
        
        cacheKey = "\(habit.id)-\(self.period.rawValue)-\((habit.completions ?? []).count)"
    }
    
    var body: some View {
        let stats = completionStats
        let grid = completionGrid
        let columns = period == .month ? 7 : (period == .year ? 26 : 7)
        

        
        return VStack(alignment: .leading, spacing: 12) {
            HabitCardHeader(habit: habit)

            // The headline figure: days done this period
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(stats.completed)")
                    .font(.title2.weight(.medium).monospacedDigit())
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                Text(stats.expected > 0 ? "of \(stats.expected) days" : "days")
                    .font(.caption)
                    .foregroundColor(Color.textSecondary(for: colorScheme))
                Spacer(minLength: 4)
                HabitCardStreak(streak: habit.currentStreak)
            }

            // Completion grid (like a small heatmap)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: columns), spacing: 3) {
                ForEach(0..<grid.count, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(grid[index] ? habit.swiftUIColor : habit.swiftUIColor.opacity(0.14))
                        .frame(height: 10)
                }
            }
            .accessibilityHidden(true)
        }
        .identityCard(tint: habit.swiftUIColor)
        .accessibilityElement(children: .combine)
        .onAppear {
            updateCache()
        }
    }
}

// MARK: - Shared habit card look

/// Header used by every habit card in Reports: the habit's icon in a tinted circle and its name.
struct HabitCardHeader: View {
    let habit: Habit
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: habit.icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(habit.swiftUIColor)
                .frame(width: 28, height: 28)
                .background(habit.swiftUIColor.opacity(0.15), in: Circle())
            Text(habit.name)
                .font(.subheadline.weight(.medium))
                .foregroundColor(Color.textPrimary(for: colorScheme))
                // Always two lines tall, so cards side by side line up
                .lineLimit(2, reservesSpace: true)
                .minimumScaleFactor(0.9)
            Spacer(minLength: 0)
        }
    }
}

/// Quiet streak label, shown from 2 days up.
struct HabitCardStreak: View {
    let streak: Int
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if streak >= 2 {
            Label("\(streak)", systemImage: "flame")
                .font(.caption.monospacedDigit())
                .foregroundColor(Color.textSecondary(for: colorScheme))
                .labelStyle(.titleAndIcon)
                .accessibilityLabel("\(streak) day streak")
        }
    }
}

private struct HabitCardModifier: ViewModifier {
    let tint: Color
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(.vertical, 16)
            .padding(.leading, 20)
            .padding(.trailing, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppTheme.page(colorScheme))
                    // The habit's ink along the leading edge, like a colored tab on a card
                    .overlay(alignment: .leading) {
                        Rectangle()
                            .fill(tint)
                            .frame(width: 4)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(tint.opacity(colorScheme == .dark ? 0.35 : 0.22), lineWidth: 1)
            }
            // Soft lift off the paper in light mode; in dark mode the border does the work
            .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.07), radius: 10, x: 0, y: 4)
            .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.04), radius: 2, x: 0, y: 1)
    }
}

extension View {
    /// The shared card style: page surface, the card's color along the leading edge,
    /// a faint border in that color and a soft shadow. Every card picks its own color
    /// so cards are easy to tell apart at a glance.
    func identityCard(tint: Color) -> some View {
        modifier(HabitCardModifier(tint: tint))
    }
}

/// Title row for non-habit cards: an icon in a tinted circle and the card's title.
struct CardTitle: View {
    let title: String
    let icon: String
    let tint: Color
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.15), in: Circle())
            Text(title)
                .font(.headline)
                .foregroundColor(Color.textPrimary(for: colorScheme))
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
