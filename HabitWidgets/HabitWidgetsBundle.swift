//
//  HabitWidgetsBundle.swift
//  HabitWidgets
//

import SwiftUI
import WidgetKit

@main
struct HabitWidgetsBundle: WidgetBundle {
    var body: some Widget {
        TodayHabitsWidget()
        MoodWeatherWidget()
        HabitStreakWidget()
        WeekWidget()
        FocusWidget()
        FocusLiveActivity()
        FocusControl()
    }
}
