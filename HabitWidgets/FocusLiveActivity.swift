//
//  FocusLiveActivity.swift
//  HabitWidgets
//
//  Focus timer on the Lock Screen and in the Dynamic Island, with Pause / Resume / End buttons.
//  The countdown is drawn by the system from `endDate`, so it keeps ticking while the app is closed.
//

import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

struct FocusLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            FocusLockScreenView(context: context)
                .activityBackgroundTint(Color(white: 0.06))
                .activitySystemActionForegroundColor(.white)
                .widgetURL(URL(string: "habittracking://focus"))
        } dynamicIsland: { context in
            let tint = focusTint(context.attributes.colorHex)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.title, systemImage: context.attributes.icon)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(tint)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    FocusTimerText(state: context.state)
                        .font(.title3.monospacedDigit().weight(.semibold))
                        .frame(maxWidth: 90, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 10) {
                        FocusProgress(context: context, tint: tint)
                        FocusControls(state: context.state, tint: tint)
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.isPaused ? "pause.fill" : context.attributes.icon)
                    .foregroundStyle(tint)
            } compactTrailing: {
                FocusTimerText(state: context.state)
                    .font(.caption.monospacedDigit())
                    .frame(maxWidth: 48)
            } minimal: {
                Image(systemName: context.state.isComplete ? "checkmark" : (context.state.isPaused ? "pause.fill" : "timer"))
                    .foregroundStyle(tint)
            }
            .widgetURL(URL(string: "habittracking://focus"))
            .keylineTint(tint)
        }
    }
}

private func isDone(_ state: FocusActivityAttributes.ContentState) -> Bool {
    state.isComplete || (!state.isPaused && state.endDate <= Date())
}

/// Lock Screen banner styled like the app's dial: dark plates with tick rings, a hub showing the
/// session state, and the readout bar crossing the dial with a live countdown.
private struct FocusLockScreenView: View {
    let context: ActivityViewContext<FocusActivityAttributes>

    var body: some View {
        let tint = focusTint(context.attributes.colorHex)
        let state = context.state
        let dial: CGFloat = 96
        HStack(spacing: 0) {
            FocusDial(size: dial, tint: tint, state: state)
                .zIndex(0)
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Label(context.attributes.title, systemImage: context.attributes.icon)
                        .lineLimit(1)
                    if let round = state.round, let rounds = state.rounds {
                        Text("\(round)/\(rounds)")
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .padding(.leading, dial * 0.3)
                // Readout bar reaches back over the dial, as in the app
                FocusTimerText(state: state)
                    .font(.system(size: 22, weight: .medium, design: .monospaced))
                    .foregroundStyle(state.isPaused ? .white.opacity(0.6) : .white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, minHeight: 32, alignment: .trailing)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(colors: [Color(white: 0.09), Color(white: 0.04)],
                                                 startPoint: .top, endPoint: .bottom))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(white: 0.22), lineWidth: 1))
                            .shadow(color: .black.opacity(0.6), radius: 8, y: 4)
                    )
                FocusProgress(context: context, tint: tint)
                    .padding(.leading, dial * 0.3)
                FocusControls(state: state, tint: tint)
                    .padding(.leading, dial * 0.3)
            }
            .padding(.leading, -dial * 0.3)
            .zIndex(1)
        }
        .padding(12)
    }
}

/// Pause or Resume, and End, as two full-width pills. They run in the app through `FocusControlBridge`.
private struct FocusControls: View {
    let state: FocusActivityAttributes.ContentState
    let tint: Color

    var body: some View {
        if !isDone(state) {
            HStack(spacing: 8) {
                if state.isPaused {
                    Button(intent: ResumeFocusIntent()) {
                        Label("Resume", systemImage: "play.fill")
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background(tint, in: Capsule())
                    }
                } else {
                    Button(intent: PauseFocusIntent()) {
                        Label("Pause", systemImage: "pause.fill")
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .background(tint, in: Capsule())
                    }
                }
                Button(intent: EndFocusIntent()) {
                    Label("End", systemImage: "stop.fill")
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(Color(white: 0.16), in: Capsule())
                        .overlay(Capsule().stroke(Color(white: 0.3), lineWidth: 1))
                }
                .accessibilityLabel("End session")
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color(white: 0.06))
            .buttonStyle(.plain)
        }
    }
}

/// Still copy of the app's dial: seconds ring outside, minutes ring, hub with the play state.
private struct FocusDial: View {
    let size: CGFloat
    let tint: Color
    let state: FocusActivityAttributes.ContentState

    private var hubSymbol: String {
        if isDone(state) { return "checkmark" }
        return state.isPaused ? "play.fill" : "pause.fill"
    }

    var body: some View {
        ZStack {
            Circle().fill(Color(white: 0.13))
            Circle().fill(Color(white: 0.11)).frame(width: size * 0.80)
            Circle().fill(Color(white: 0.14)).frame(width: size * 0.62)
            ticks(count: 60, radius: size * 0.47, every: 5)
            ticks(count: 12, radius: size * 0.37, every: 1)
            Circle().fill(Color(white: 0.16)).frame(width: size * 0.40)
            Circle()
                .fill(RadialGradient(colors: [Color(white: 0.18), Color(white: 0.05)],
                                     center: .init(x: 0.4, y: 0.34), startRadius: 0, endRadius: size * 0.2))
                .frame(width: size * 0.33)
            Image(systemName: hubSymbol)
                .font(.system(size: size * 0.11, weight: .bold))
                .foregroundStyle(tint)
                .shadow(color: tint, radius: 6)
        }
        .frame(width: size, height: size)
    }

    private func ticks(count: Int, radius: CGFloat, every: Int) -> some View {
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                let major = i % every == 0
                Rectangle()
                    .fill(Color(white: major ? 0.55 : 0.30))
                    .frame(width: major ? 1.5 : 1, height: major ? 6 : 4)
                    .offset(y: -radius + 3)
                    .rotationEffect(.degrees(Double(i) * 360 / Double(count)))
            }
        }
    }
}

/// The timer's cyan when no habit is chosen, otherwise the habit's colour.
private func focusTint(_ hex: String) -> Color {
    hex.uppercased() == "#8FE3FF"
        ? Color(red: 0.56, green: 0.89, blue: 1.0)
        : Ink.nearest(toHex: hex).color
}

/// Live countdown, the frozen time while paused, or "Done" once finished.
private struct FocusTimerText: View {
    let state: FocusActivityAttributes.ContentState

    var body: some View {
        if isDone(state) {
            Text("Done")
        } else if let paused = state.pausedRemaining {
            Text(Duration.seconds(paused).formatted(.time(pattern: paused >= 3600 ? .hourMinuteSecond : .minuteSecond)))
        } else {
            Text(timerInterval: Date()...state.endDate, countsDown: true)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct FocusProgress: View {
    let context: ActivityViewContext<FocusActivityAttributes>
    let tint: Color

    var body: some View {
        let state = context.state
        let total = max(1, context.attributes.totalSeconds)
        if isDone(state) {
            Text("Session complete 🎉")
                .font(.caption)
                .foregroundStyle(.secondary)
        } else if let paused = state.pausedRemaining {
            ProgressView(value: Double(total - min(paused, total)), total: Double(total))
                .tint(tint.opacity(0.6))
                .scaleEffect(y: 0.6, anchor: .center)
        } else {
            let start = state.endDate.addingTimeInterval(-TimeInterval(total))
            ProgressView(timerInterval: start...state.endDate, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .tint(tint)
            .scaleEffect(y: 0.6, anchor: .center)
        }
    }
}

#Preview("Lock Screen", as: .content, using: FocusActivityAttributes(title: "Read", icon: "book.fill", colorHex: "#5856D6", totalSeconds: 1500)) {
    FocusLiveActivity()
} contentStates: {
    FocusActivityAttributes.ContentState(endDate: Date().addingTimeInterval(900), round: 2, rounds: 4)
    FocusActivityAttributes.ContentState(endDate: Date().addingTimeInterval(600), pausedRemaining: 600, round: 2, rounds: 4)
    FocusActivityAttributes.ContentState(endDate: Date(), isComplete: true)
}
