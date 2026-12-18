//
//  FocusControl.swift
//  HabitWidgets
//
//  Control Center / Lock Screen / Action button control that opens Habitizer and starts focus.
//

import AppIntents
import SwiftUI
import WidgetKit

struct FocusControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "ca.yildirim.HabitTracking.focusControl") {
            ControlWidgetButton(action: StartFocusControlIntent()) {
                Label("Start Focus", systemImage: "timer")
            }
        }
        .displayName("Start Focus")
        .description("Opens Habitizer and starts a focus session.")
    }
}
