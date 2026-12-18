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
        FocusLiveActivity()
        FocusControl()
    }
}
