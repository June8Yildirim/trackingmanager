//
//  WidgetShared.swift
//  HabitWidgets
//
//  Pieces the widgets share: a timeline that refreshes at midnight, deep links and the tick button.
//

import AppIntents
import SwiftUI
import WidgetKit

enum WidgetLink {
    static let today = URL(string: "habittracking://today")!
    static let mood = URL(string: "habittracking://mood")!
    static let reports = URL(string: "habittracking://reports")!
    static let focus = URL(string: "habittracking://focus")!

    /// Opens the Focus tab and starts a session on this habit.
    static func focus(on habitID: String) -> URL {
        URL(string: "habittracking://focus?habit=\(habitID)") ?? focus
    }
}

extension Timeline {
    /// One entry, replaced just after midnight. Check-ins reload every widget as they happen.
    static func untilMidnight(_ entry: EntryType, now: Date = Date()) -> Timeline {
        let calendar = Calendar.current
        let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now.addingTimeInterval(3600)
        return Timeline(entries: [entry], policy: .after(midnight.addingTimeInterval(60)))
    }
}

/// Ring filled to `fraction`, with anything in the middle.
struct WidgetRing<Label: View>: View {
    let fraction: Double
    let color: Color
    var lineWidth: CGFloat = 6
    @ViewBuilder let label: Label

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(1, max(0, fraction)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .widgetAccentable()
            label
        }
        .padding(lineWidth / 2)
    }
}
