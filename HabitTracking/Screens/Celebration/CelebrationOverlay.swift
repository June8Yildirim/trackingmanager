//
//  CelebrationOverlay.swift
//  HabitTracking
//
//  When a habit reaches today's target: a congratulations toast slides in from
//  the top while confetti falls. When it was the last habit of the day,
//  fireworks burst as well. Sits above every tab, never blocks touches.
//

import SwiftUI
import SwiftData

struct Celebration: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    /// Every habit due today is done: bigger celebration with fireworks.
    let isAllDone: Bool
}

struct CelebrationOverlay: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("celebrations.enabled") private var isEnabled = true
    @State private var celebration: Celebration?

    private static let cheers = ["Nice work!", "Way to go!", "Habit done!", "Crushed it!", "Keep it up!"]

    var body: some View {
        ZStack(alignment: .top) {
            if let celebration {
                if !reduceMotion {
                    ConfettiView(color: celebration.color, withFireworks: celebration.isAllDone)
                        .id(celebration.id)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
                CelebrationToast(celebration: celebration)
                    .id(celebration.id)
                    .padding(.horizontal, 16)
                    .padding(.top, topInset + 6)
                    .onTapGesture { dismiss() }
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .sensoryFeedback(.success, trigger: celebration?.id) { _, new in new != nil }
        .onReceive(NotificationCenter.default.publisher(for: .habitCompleted)) { note in
            guard isEnabled, let id = note.userInfo?["id"] as? UUID else { return }
            celebrate(habitID: id)
        }
        #if DEBUG
        // Design checks: `-demoCelebration one` or `-demoCelebration all` plays one at launch.
        .task {
            guard let kind = UserDefaults.standard.string(forKey: "demoCelebration") else { return }
            try? await Task.sleep(for: .seconds(1.5))
            withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                celebration = Celebration(
                    title: kind == "all" ? "All done for today! 🎉" : "Nice work!",
                    subtitle: kind == "all" ? "Every habit ticked off. Enjoy the rest of your day." : "Meditation complete · 🔥 5 in a row",
                    icon: kind == "all" ? "star.fill" : "brain.head.profile",
                    color: .orange, isAllDone: kind == "all")
            }
        }
        #endif
        .task(id: celebration?.id) {
            guard let current = celebration else { return }
            try? await Task.sleep(for: .seconds(current.isAllDone ? 4 : 3))
            if celebration?.id == current.id { dismiss() }
        }
    }

    /// The overlay sits on a full-screen TabView, which reports no safe area,
    /// so keep the toast below the status bar and Dynamic Island by hand.
    private var topInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.top ?? 0
    }

    private func dismiss() {
        withAnimation(.easeIn(duration: 0.25)) { celebration = nil }
    }

    private func celebrate(habitID: UUID) {
        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == habitID })
        guard let habit = try? modelContext.fetch(descriptor).first else { return }

        let today = Date()
        let active = (try? modelContext.fetch(FetchDescriptor<Habit>()))?
            .filter { $0.status == .active && $0.isScheduledForDate(today) } ?? []
        let allDone = active.count > 1 && active.allSatisfy { HabitActions.isDone($0, on: today) }

        let streak = habit.currentStreak > 1 ? " · 🔥 \(habit.currentStreak) in a row" : ""
        let next = Celebration(
            title: allDone ? "All done for today! 🎉" : (Self.cheers.randomElement() ?? "Nice work!"),
            subtitle: allDone ? "Every habit ticked off. Enjoy the rest of your day." : "\(habit.name) complete\(streak)",
            icon: allDone ? "star.fill" : habit.icon,
            color: habit.swiftUIColor,
            isAllDone: allDone
        )
        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) { celebration = next }
        AccessibilityNotification.Announcement("\(next.title) \(next.subtitle)").post()
    }
}

// MARK: - Toast

private struct CelebrationToast: View {
    let celebration: Celebration
    @State private var popped = false

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(celebration.color.gradient)
                Image(systemName: celebration.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 42, height: 42)
            .scaleEffect(popped ? 1 : 0.4)
            .rotationEffect(.degrees(popped ? 0 : -30))

            VStack(alignment: .leading, spacing: 2) {
                Text(celebration.title)
                    .font(.headline)
                Text(celebration.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(celebration.color.opacity(0.5), lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.15), radius: 14, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Tap to dismiss")
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5).delay(0.1)) { popped = true }
        }
    }
}

// MARK: - Confetti and fireworks

/// A short burst of particles drawn with Canvas: confetti falls from the top;
/// fireworks (when asked) burst from three points and fall with gravity.
struct ConfettiView: View {
    let color: Color
    var withFireworks = false

    private struct Particle {
        enum Shape { case strip, square, dot }
        var origin: CGPoint      // unit coordinates (0...1)
        var velocity: CGVector   // points per second
        var gravity: Double
        var delay: Double
        var color: Color
        var size: CGSize
        var spin: Double         // degrees per second
        var sway: Double         // side-to-side flutter amplitude
        var shape: Shape
    }

    @State private var start = Date()
    @State private var particles: [Particle] = []
    private let duration = 3.4

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince(start)
            Canvas { context, size in
                for p in particles {
                    let t = elapsed - p.delay
                    guard t > 0 else { continue }
                    let x = p.origin.x * size.width + p.velocity.dx * t + sin(t * 6 + p.spin) * p.sway
                    let y = p.origin.y * size.height + p.velocity.dy * t + 0.5 * p.gravity * t * t
                    let fade = max(0, min(1, (duration - elapsed) / 0.8))
                    guard fade > 0, y < size.height + 40 else { continue }

                    var piece = context
                    piece.opacity = fade
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .degrees(p.spin * t))
                    let rect = CGRect(x: -p.size.width / 2, y: -p.size.height / 2, width: p.size.width, height: p.size.height)
                    switch p.shape {
                    case .dot:
                        piece.addFilter(.shadow(color: p.color, radius: 3))
                        piece.fill(Path(ellipseIn: rect), with: .color(p.color))
                    case .strip, .square:
                        // Squash one axis over time so pieces look like they tumble
                        piece.scaleBy(x: 1, y: abs(cos(t * 5 + p.spin)))
                        piece.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(p.color))
                    }
                }
            }
        }
        .onAppear {
            start = Date()
            particles = Self.makeConfetti(color) + (withFireworks ? Self.makeFireworks(color) : [])
        }
    }

    private static func palette(_ base: Color) -> [Color] {
        [base, base, .pink, .orange, .yellow, .mint, .blue, .purple]
    }

    private static func makeConfetti(_ base: Color) -> [Particle] {
        let colors = palette(base)
        return (0..<90).map { _ in
            let shape: Particle.Shape = Bool.random() ? .strip : .square
            return Particle(
                origin: CGPoint(x: .random(in: -0.05...1.05), y: .random(in: -0.12 ... -0.02)),
                velocity: CGVector(dx: .random(in: -40...40), dy: .random(in: 90...240)),
                gravity: .random(in: 90...160),
                delay: .random(in: 0...0.5),
                color: colors.randomElement()!,
                size: shape == .strip ? CGSize(width: 6, height: 12) : CGSize(width: 8, height: 8),
                spin: .random(in: -360...360),
                sway: .random(in: 6...22),
                shape: shape
            )
        }
    }

    private static func makeFireworks(_ base: Color) -> [Particle] {
        let colors = palette(base)
        let bursts: [(CGPoint, Double)] = [
            (CGPoint(x: 0.25, y: 0.3), 0.15), (CGPoint(x: 0.75, y: 0.25), 0.55), (CGPoint(x: 0.5, y: 0.45), 0.95)
        ]
        return bursts.flatMap { center, delay in
            let burstColor = colors.randomElement()!
            return (0..<44).map { i in
                let angle = Double(i) / 44 * 2 * .pi + .random(in: -0.08...0.08)
                let speed = Double.random(in: 120...280)
                return Particle(
                    origin: center,
                    velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                    gravity: 220,
                    delay: delay,
                    color: Bool.random() ? burstColor : .white,
                    size: CGSize(width: 5, height: 5),
                    spin: 0,
                    sway: 0,
                    shape: .dot
                )
            }
        }
    }
}

#Preview("Habit done") {
    ZStack(alignment: .top) {
        Color(.systemBackground).ignoresSafeArea()
        ConfettiView(color: .orange).ignoresSafeArea()
        CelebrationToast(celebration: Celebration(
            title: "Nice work!", subtitle: "Meditation complete · 🔥 5 in a row",
            icon: "brain.head.profile", color: .orange, isAllDone: false))
            .padding()
    }
}

#Preview("All done") {
    ZStack(alignment: .top) {
        Color.black.ignoresSafeArea()
        ConfettiView(color: .purple, withFireworks: true).ignoresSafeArea()
        CelebrationToast(celebration: Celebration(
            title: "All done for today! 🎉", subtitle: "Every habit ticked off. Enjoy the rest of your day.",
            icon: "star.fill", color: .purple, isAllDone: true))
            .padding()
    }
}
