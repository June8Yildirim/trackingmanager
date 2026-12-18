//
//  FocusBreakView.swift
//  HabitTracking
//
//  What the Focus tab shows during a break: a breathing guide instead of the dial, the time left,
//  a few things to do, and buttons to stretch the break or go straight into the next round.
//

import SwiftUI

struct FocusBreakView: View {
    /// Seconds left in the break.
    let remaining: Int
    let phase: FocusPhase
    /// The focus round that just finished.
    let round: Int
    let rounds: Int
    let cyclesEnabled: Bool
    let isRunning: Bool
    /// When the break ends (and the next round can start), while it runs.
    let endDate: Date?
    var onAddTime: () -> Void = {}
    var onStartNextRound: () -> Void = {}
    var onStartBreak: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var suggestion: BreakSuggestion?

    static let lavender = Color(red: 0.70, green: 0.64, blue: 1.0)

    var body: some View {
        VStack(spacing: 28) {
            VStack(spacing: 14) {
                Text(badgeText)
                    .font(.caption.weight(.semibold).monospaced())
                    .tracking(1.5)
                    .textCase(.uppercase)
                    .foregroundStyle(Self.lavender)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .overlay(Capsule().stroke(Self.lavender.opacity(0.5), lineWidth: 1))
                Text("Drift for a moment")
                    .font(.title2.weight(.light))
                    .foregroundStyle(.white.opacity(0.85))
            }

            BreathingOrb(reduceMotion: reduceMotion)
                .frame(width: 250, height: 250)

            VStack(spacing: 6) {
                Text(Self.clock(remaining))
                    .font(.system(size: 64, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(reduceMotion ? nil : .default, value: remaining)
                    .accessibilityLabel("\(remaining / 60) minutes \(remaining % 60) seconds left")
                Text(subtitle)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.55))
            }

            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(BreakSuggestion.for(phase)) { item in
                        Button {
                            withAnimation(.snappy) { suggestion = suggestion == item ? nil : item }
                        } label: {
                            Text(item.title)
                                .font(.footnote.weight(.medium))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .foregroundStyle(.white.opacity(suggestion == item ? 1 : 0.8))
                                .background(suggestion == item ? Self.lavender.opacity(0.25) : .white.opacity(0.06),
                                            in: Capsule())
                                .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(suggestion == item ? .isSelected : [])
                    }
                }
                .sensoryFeedback(.selection, trigger: suggestion)
                if let suggestion {
                    Text(suggestion.tip)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .transition(.opacity)
                }
            }

            HStack(spacing: 12) {
                if isRunning {
                    Button(action: onAddTime) {
                        Text("Add 2 min").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BreakButtonStyle(filled: false))
                } else {
                    Button(action: onStartBreak) {
                        Text("Start break").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BreakButtonStyle(filled: false))
                }
                Button(action: onStartNextRound) {
                    Text(cyclesEnabled ? "Start next round" : "Start focus").frame(maxWidth: .infinity)
                }
                .buttonStyle(BreakButtonStyle(filled: true))
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: 480)
    }

    private var badgeText: String {
        if phase == .longBreak { return "Cycle complete" }
        return cyclesEnabled ? "Round \(round) of \(rounds) complete" : "Session complete"
    }

    private var subtitle: String {
        let kind = phase == .longBreak ? "long break" : "short break"
        if let endDate, isRunning {
            return "\(kind) · next round at \(endDate.formatted(date: .omitted, time: .shortened))"
        }
        return "\(kind) · paused"
    }

    static func clock(_ seconds: Int) -> String {
        let h = seconds / 3600, m = (seconds % 3600) / 60, s = seconds % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Breathing orb

/// Breathe in for 4 seconds, hold for 2, out for 6. The orb swells and settles with the breath,
/// and a small dot travels the ring once per breath.
private struct BreathingOrb: View {
    let reduceMotion: Bool

    private static let inhale = 4.0, hold = 2.0, exhale = 6.0
    private static var cycle: Double { inhale + hold + exhale }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
            let t = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: Self.cycle)
            let (label, fill) = breath(at: t)
            let scale = reduceMotion ? 0.86 : 0.72 + 0.28 * fill
            GeometryReader { geo in
                let size = min(geo.size.width, geo.size.height)
                ZStack {
                    // Soft glow and the outer ring
                    Circle()
                        .fill(RadialGradient(colors: [FocusBreakView.lavender.opacity(0.25), .clear],
                                             center: .center, startRadius: size * 0.2, endRadius: size * 0.6))
                        .scaleEffect(1.15)
                    Circle()
                        .stroke(.white.opacity(0.12), lineWidth: 1)
                    // Breath position on the ring
                    Circle()
                        .fill(FocusBreakView.lavender)
                        .frame(width: 7, height: 7)
                        .offset(y: size / 2)
                        .rotationEffect(.degrees(t / Self.cycle * 360))
                        .opacity(reduceMotion ? 0 : 1)
                    // The orb
                    Circle()
                        .fill(RadialGradient(colors: [Color(red: 0.80, green: 0.76, blue: 1.0),
                                                      Color(red: 0.55, green: 0.47, blue: 0.95),
                                                      Color(red: 0.38, green: 0.31, blue: 0.80)],
                                             center: .init(x: 0.38, y: 0.3),
                                             startRadius: 0, endRadius: size * 0.42))
                        .frame(width: size * 0.78, height: size * 0.78)
                        .scaleEffect(scale)
                        .shadow(color: FocusBreakView.lavender.opacity(0.45), radius: 30)
                    VStack(spacing: 6) {
                        Text(label)
                            .font(.title3.weight(.medium))
                            .foregroundStyle(Color(white: 0.08))
                        Text("4 · HOLD · 6")
                            .font(.caption2.monospaced())
                            .tracking(1.5)
                            .foregroundStyle(Color(white: 0.08).opacity(0.6))
                    }
                }
                .frame(width: size, height: size)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Breathing guide: breathe in for 4 seconds, hold for 2, breathe out for 6")
        }
    }

    /// The current step and how full the breath is (0...1).
    private func breath(at t: Double) -> (String, Double) {
        if t < Self.inhale {
            return ("Breathe in", ease(t / Self.inhale))
        } else if t < Self.inhale + Self.hold {
            return ("Hold", 1)
        } else {
            return ("Breathe out", 1 - ease((t - Self.inhale - Self.hold) / Self.exhale))
        }
    }

    private func ease(_ x: Double) -> Double { 0.5 - cos(x * .pi) / 2 }
}

// MARK: - Suggestions

private struct BreakSuggestion: Identifiable, Hashable {
    let title: String
    let tip: String
    var id: String { title }

    static func `for`(_ phase: FocusPhase) -> [BreakSuggestion] {
        let stretch = BreakSuggestion(title: "Stretch", tip: "Roll your shoulders back, reach up tall, then loosen your neck side to side.")
        let hydrate = BreakSuggestion(title: "Hydrate", tip: "Get up and pour yourself a glass of water.")
        let eyes = BreakSuggestion(title: "Look far away", tip: "Rest your eyes on something across the room or out a window for 20 seconds.")
        let walk = BreakSuggestion(title: "Walk", tip: "Take a short walk, even just around the room. Leave your phone behind.")
        return phase == .longBreak ? [walk, hydrate, eyes] : [stretch, hydrate, eyes]
    }
}

private struct BreakButtonStyle: ButtonStyle {
    let filled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .padding(.vertical, 16)
            .foregroundStyle(filled ? Color(white: 0.08) : .white)
            .background(filled ? FocusBreakView.lavender : .white.opacity(0.06), in: Capsule())
            .overlay(Capsule().stroke(.white.opacity(filled ? 0 : 0.14), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

#Preview {
    ZStack {
        Color(white: 0.05).ignoresSafeArea()
        FocusBreakView(remaining: 252, phase: .shortBreak, round: 3, rounds: 4, cyclesEnabled: true,
                       isRunning: true, endDate: Date().addingTimeInterval(252))
    }
}
