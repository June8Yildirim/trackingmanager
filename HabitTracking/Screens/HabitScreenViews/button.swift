//
//  button.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-12-06.
//
//  HabitProgressButton: one animated button for every kind of habit, used on Home.
//
//  Goal types
//   .once              tap = done / undo
//   .count(10)         tap = +1, the ring fills step by step
//   .duration(600)     tap = start / pause the timer, the ring fills as time passes
//
//  Animations (only transform, opacity and stroke trim, so they stay smooth)
//   Press          → 0.96 squish within 100ms
//   Partial step   → ring advances with a spring, number rolls, small pulse, "increase" haptic
//   Timer running  → ring sweeps once a second, start/stop haptics
//   Goal reached   → fill grows from the center, check draws in, ink-dot burst + bounce, success haptic
//   Long-press     → "Undo one" (count) and "Reset"
//   Reduce Motion  → no pulse, bounce or burst; short cross-fades only (haptics stay)
//
//  The button doesn't own the habit's data: the row passes the current value and
//  handles taps, so the timer keeps counting from the wall clock while the app is closed.
//  Celebrations and haptics only follow a tap, never a data change such as swiping
//  to another day.
//

import SwiftUI

// MARK: - Goal

enum HabitGoal: Equatable {
    case once
    case count(Int)
    case duration(TimeInterval)   // seconds

    var target: Double {
        switch self {
        case .once:               1
        case .count(let n):       Double(max(n, 1))
        case .duration(let secs): max(secs, 1)
        }
    }
}

// MARK: - Button

struct HabitProgressButton: View {
    let goal: HabitGoal
    /// 0/1 for .once, number done for .count, seconds done for .duration
    let value: Double
    /// Whether the goal is met. Usually `value >= goal.target`, but a habit can also be
    /// marked done another way (Siri, a notification), so the row passes it in.
    var isComplete: Bool? = nil
    var isRunning: Bool = false
    var tint: Color = Ink.fern.color
    var size: CGFloat = 40
    /// 0...1: how much of the ring is drawn. Animated from 0 when a habit is first added.
    var drawIn: Double = 1
    var onTap: () -> Void
    var onUndoOne: (() -> Void)? = nil
    var onReset: (() -> Void)? = nil
    /// Add or edit a note and mood on the day's check-in (F-01).
    var onNote: (() -> Void)? = nil
    /// Skip the day, or undo the skip (F-02). `isSkipped` picks the label.
    var onSkip: (() -> Void)? = nil
    var isSkipped = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stepTrigger = 0
    @State private var celebrateTrigger = 0
    @State private var successTrigger = 0
    @State private var undoTrigger = 0
    @State private var awaitingTapResult = false

    private var complete: Bool { isComplete ?? (value >= goal.target) }
    private var progress: Double { complete ? 1 : min(max(value / goal.target, 0), 1) }
    private var ringWidth: CGFloat { max(2.5, size * 0.09) }

    var body: some View {
        Button(action: tap) {
            ZStack {
                // Track (draws itself in when the habit is new)
                Circle()
                    .trim(from: 0, to: drawIn)
                    .stroke(tint.opacity(drawIn < 1 ? 0.7 : 0.2),
                            style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                // Progress ring
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(progressAnimation, value: progress)

                // Completion fill
                Circle()
                    .fill(tint)
                    .scaleEffect(complete || reduceMotion ? 1 : 0.001)
                    .opacity(complete ? 1 : 0)
                    .animation(fillAnimation, value: complete)

                // Center content: count / timer / play icon
                centerLabel
                    .opacity(complete ? 0 : 1)

                // Checkmark
                Checkmark()
                    .trim(from: 0, to: complete || reduceMotion ? 1 : 0)
                    .stroke(.white, style: StrokeStyle(lineWidth: max(2, size * 0.08),
                                                       lineCap: .round, lineJoin: .round))
                    .frame(width: size * 0.42, height: size * 0.42)
                    .opacity(complete ? 1 : 0)
                    .animation(checkmarkAnimation, value: complete)
            }
            .padding(ringWidth / 2)
            .frame(width: size, height: size)
            // Small pulse on each partial step
            .keyframeAnimator(initialValue: 1.0, trigger: stepTrigger) { [reduceMotion] content, scale in
                content.scaleEffect(reduceMotion ? 1 : scale)
            } keyframes: { _ in
                KeyframeTrack {
                    SpringKeyframe(1.06, duration: 0.12)
                    SpringKeyframe(1.0, duration: 0.25, spring: .smooth)
                }
            }
            // Bigger bounce when the goal is reached
            .keyframeAnimator(initialValue: 1.0, trigger: celebrateTrigger) { content, scale in
                content.scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    SpringKeyframe(0.94, duration: 0.10)
                    SpringKeyframe(1.08, duration: 0.18, spring: .bouncy)
                    SpringKeyframe(1.0, duration: 0.30, spring: .smooth)
                }
            }
            .overlay {
                CompletionBurst(trigger: celebrateTrigger, tint: tint, size: size)
                    .allowsHitTesting(false)
            }
            .frame(width: max(44, size), height: max(44, size)) // full tap target
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScaleButtonStyle())
        .contextMenu { menuItems }
        // Haptics, all tied to the user's own actions
        .sensoryFeedback(.success, trigger: successTrigger)
        .sensoryFeedback(.increase, trigger: stepTrigger)
        .sensoryFeedback(.impact(weight: .light), trigger: undoTrigger)
        .sensoryFeedback(trigger: isRunning) { _, running in running ? .start : .stop }
        .onChange(of: complete) { _, done in
            guard awaitingTapResult else { return }
            awaitingTapResult = false
            if done {
                successTrigger += 1
                if !reduceMotion { celebrateTrigger += 1 }
            } else {
                undoTrigger += 1
            }
        }
        .onChange(of: value) { old, new in
            guard awaitingTapResult, !complete, new > old, !isRunning else { return }
            awaitingTapResult = false
            stepTrigger += 1
        }
        // Accessibility
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityValue(accessibilityValueText)
        .accessibilityAdjustableAction { direction in
            guard case .count = goal else { return }
            if direction == .increment { tap() } else { onUndoOne?() }
        }
    }

    // MARK: Center label

    @ViewBuilder
    private var centerLabel: some View {
        switch goal {
        case .once:
            EmptyView()

        case .count:
            // Just the number done; the row says "of 8 glasses"
            Text("\(Int(value))")
                .font(.system(size: size * 0.34, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText(value: value))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .animation(reduceMotion ? nil : .snappy(duration: 0.25), value: value)

        case .duration:
            Image(systemName: isRunning ? "pause.fill" : "play.fill")
                .font(.system(size: size * 0.3, weight: .semibold))
                .foregroundStyle(tint)
                .offset(x: isRunning ? 0 : size * 0.02)   // optical centering of the play triangle
                .contentTransition(.symbolEffect(.replace))
        }
    }

    @ViewBuilder
    private var menuItems: some View {
        if case .count = goal, value > 0, let onUndoOne {
            Button("Undo one", systemImage: "minus.circle", action: onUndoOne)
        }
        if let onNote {
            Button("Add Note", systemImage: "square.and.pencil", action: onNote)
        }
        if let onSkip, isSkipped || !complete {
            Button(isSkipped ? "Undo Skip" : "Skip This Day",
                   systemImage: isSkipped ? "arrow.uturn.backward" : "forward", action: onSkip)
        }
        if (value > 0 || complete), let onReset {
            Button("Reset", systemImage: "arrow.counterclockwise", role: .destructive, action: onReset)
        }
    }

    // MARK: Actions

    private func tap() {
        // Counted and timed goals stay done once reached; undo is in the long-press menu.
        if complete, goal != .once { return }
        awaitingTapResult = true
        onTap()
        // If the tap didn't change anything right away (e.g. starting a timer), forget it,
        // so a later data change can't trigger a celebration.
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            awaitingTapResult = false
        }
    }

    private var progressAnimation: Animation? {
        if reduceMotion { return nil }
        // A running timer sweeps steadily; taps spring forward.
        return isRunning ? .linear(duration: 1) : .spring(duration: 0.35, bounce: 0.2)
    }

    private var fillAnimation: Animation {
        if reduceMotion { return .easeInOut(duration: 0.15) }
        return complete ? .spring(duration: 0.45, bounce: 0.3) : .snappy(duration: 0.2)
    }

    private var checkmarkAnimation: Animation {
        if reduceMotion { return .easeInOut(duration: 0.15) }
        return complete ? .easeOut(duration: 0.25).delay(0.12) : .easeIn(duration: 0.12)
    }

    // MARK: Helpers

    static func clock(_ seconds: Double) -> String {
        let s = Int(seconds)
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    private var accessibilityLabelText: String {
        switch goal {
        case .once:     complete ? "Completed" : "Mark as complete"
        case .count:    "Add one"
        case .duration: isRunning ? "Pause timer" : "Start timer"
        }
    }

    private var accessibilityValueText: String {
        switch goal {
        case .once:               complete ? "Done" : "Not done"
        case .count(let target):  "\(Int(value)) of \(target)"
        case .duration(let secs): "\(Int(value) / 60) of \(Int(secs) / 60) minutes"
        }
    }
}

// MARK: - Checkmark

struct Checkmark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.midY + rect.height * 0.05))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.maxY - rect.height * 0.15))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.05, y: rect.minY + rect.height * 0.18))
        return path
    }
}

// MARK: - Burst

private struct CompletionBurst: View {
    let trigger: Int
    let tint: Color
    let size: CGFloat
    private let count = 8

    struct Particle {
        var distance: CGFloat = 0
        var opacity: Double = 0
        var scale: CGFloat = 1
    }

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                let angle = Double(index) / Double(count) * 2 * .pi
                Circle()
                    .fill(index.isMultiple(of: 2) ? tint : tint.opacity(0.55))
                    .frame(width: size * 0.12, height: size * 0.12)
                    .keyframeAnimator(initialValue: Particle(), trigger: trigger) { content, p in
                        content
                            .scaleEffect(p.scale)
                            .opacity(p.opacity)
                            .offset(x: cos(angle) * p.distance, y: sin(angle) * p.distance)
                    } keyframes: { _ in
                        KeyframeTrack(\.distance) {
                            MoveKeyframe(size * 0.45)
                            SpringKeyframe(size * 0.9, duration: 0.45, spring: .snappy)
                        }
                        KeyframeTrack(\.opacity) {
                            MoveKeyframe(1)
                            LinearKeyframe(1, duration: 0.2)
                            LinearKeyframe(0, duration: 0.22)
                        }
                        KeyframeTrack(\.scale) {
                            MoveKeyframe(1)
                            CubicKeyframe(0.2, duration: 0.45)
                        }
                    }
            }
        }
    }
}

// MARK: - Press feedback

/// Press feedback for buttons: a quick scale-down on touch, or a dim with Reduce Motion.
struct PressScaleButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .opacity(configuration.isPressed && reduceMotion ? 0.7 : 1)
            .animation(.snappy(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Preview

/// Self-contained demo row: holds its own value and runs a wall-clock timer.
private struct DemoHabitRow: View {
    let title: String
    let goal: HabitGoal
    var unit: String = ""
    let tint: Color
    @State var value: Double
    @State private var startedAt: Date?
    @State private var baseValue: Double = 0
    @State private var ticker: Timer?

    var body: some View {
        HStack(spacing: 8) {
            HabitProgressButton(
                goal: goal, value: value, isRunning: startedAt != nil, tint: tint,
                onTap: tap,
                onUndoOne: { value = max(0, value - 1) },
                onReset: { stop(); value = 0 }
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.medium))
                Text(subtitle)
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText(value: value))
            }
        }
    }

    private var subtitle: String {
        switch goal {
        case .once: return value >= 1 ? "Done today" : "Once a day"
        case .count(let target): return "\(Int(value)) of \(target) \(unit)"
        case .duration(let secs):
            return "\(HabitProgressButton.clock(value)) of \(HabitProgressButton.clock(secs))"
        }
    }

    private func tap() {
        switch goal {
        case .once: value = value >= 1 ? 0 : 1
        case .count: value = min(value + 1, goal.target)
        case .duration: startedAt == nil ? start() : stop()
        }
    }

    private func start() {
        startedAt = Date()
        baseValue = value
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                guard let startedAt else { return }
                value = min(baseValue + Date().timeIntervalSince(startedAt), goal.target)
                if value >= goal.target { stop() }
            }
        }
    }

    private func stop() {
        ticker?.invalidate()
        ticker = nil
        startedAt = nil
    }
}

#Preview("Habit buttons") {
    List {
        DemoHabitRow(title: "Take vitamins", goal: .once, tint: Ink.tangerine.color, value: 0)
        DemoHabitRow(title: "Drink water", goal: .count(8), unit: "glasses", tint: Ink.sky.color, value: 2)
        DemoHabitRow(title: "Meditate", goal: .duration(600), tint: Ink.violet.color, value: 180)
        DemoHabitRow(title: "Plank (quick demo)", goal: .duration(10), tint: Ink.fern.color, value: 0)
    }
    .scrollContentBackground(.hidden)
    .background(AppTheme.paper(.light))
}
