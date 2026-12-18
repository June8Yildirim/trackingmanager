import SwiftUI

/// Design 1 — "Aurora Ring"
/// Black disc with drifting teal aurora glow, a white progress arc,
/// segment numbers around the inner dial and a floating elapsed-time label.
struct AuroraRingTimer: View {

    @StateObject private var engine = PomodoroEngine(minutes: 25)
    @State private var drift = false

    private let segments = ["01", "02", "03", "04", "05"]

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)

            ZStack {
                Color.black.ignoresSafeArea()

                ZStack {
                    // Outer black disc
                    Circle()
                        .fill(Color.black)
                        .shadow(color: .black.opacity(0.8), radius: 24)

                    // Aurora glow blobs, softly drifting
                    auroraGlow(side: side)
                        .clipShape(Circle())

                    // Track ring
                    Circle()
                        .stroke(Color.white.opacity(0.10), lineWidth: side * 0.055)
                        .frame(width: side * 0.62, height: side * 0.62)

                    // Progress arc
                    Circle()
                        .trim(from: 0, to: engine.progress)
                        .stroke(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.55)],
                                startPoint: .leading, endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: side * 0.055, lineCap: .round)
                        )
                        .frame(width: side * 0.62, height: side * 0.62)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.1), value: engine.progress)

                    // Elapsed-time label riding just outside the arc head
                    Text(PomodoroEngine.mmss(engine.elapsed))
                        .font(.system(size: side * 0.038, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                        .offset(y: -side * 0.40)
                        .rotationEffect(.degrees(engine.progress * 360 + 12))
                        .animation(.linear(duration: 0.1), value: engine.progress)

                    // Inner dial
                    innerDial(side: side)

                    // Side branding
                    Text("Pomodoro\nFocus\nTimer")
                        .font(.system(size: side * 0.03, weight: .regular))
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, side * 0.06)
                }
                .frame(width: side, height: side)
                .onTapGesture { engine.toggle() }
                .onLongPressGesture { engine.reset() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                drift = true
            }
        }
    }

    // MARK: - Pieces

    private func auroraGlow(side: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.15, green: 0.85, blue: 0.80))
                .frame(width: side * 0.45)
                .offset(x: side * (drift ? 0.28 : 0.18), y: -side * 0.05)
                .blur(radius: side * 0.14)
                .opacity(0.75)

            Circle()
                .fill(Color(red: 0.35, green: 0.95, blue: 0.65))
                .frame(width: side * 0.30)
                .offset(x: -side * 0.20, y: side * (drift ? 0.30 : 0.24))
                .blur(radius: side * 0.12)
                .opacity(0.55)

            Circle()
                .fill(Color(red: 0.60, green: 1.0, blue: 0.85))
                .frame(width: side * 0.22)
                .offset(x: side * 0.05, y: -side * (drift ? 0.30 : 0.24))
                .blur(radius: side * 0.11)
                .opacity(0.40)
        }
    }

    private func innerDial(side: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.07))
                .frame(width: side * 0.48, height: side * 0.48)
                .shadow(color: .black.opacity(0.7), radius: 18)

            // Segment numbers around the inner edge
            ForEach(Array(segments.enumerated()), id: \.offset) { index, label in
                let angle = Double(index) / Double(segments.count) * 360
                Text(label)
                    .font(.system(size: side * 0.028, weight: .medium, design: .rounded))
                    .foregroundStyle(index == 0 ? .white : .white.opacity(0.25))
                    .rotationEffect(.degrees(-angle))
                    .offset(y: -side * 0.195)
                    .rotationEffect(.degrees(angle))
            }

            // Tiny caret above the active segment
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: side * 0.016))
                .foregroundStyle(.white.opacity(0.8))
                .offset(y: -side * 0.225)

            Text(centerLabel)
                .font(.system(size: side * 0.055, weight: .regular))
                .foregroundStyle(.white)
        }
    }

    private var centerLabel: String {
        engine.remaining >= 60
            ? "\(Int(engine.remaining / 60)) Minuten"
            : "\(Int(engine.remaining)) Sekunden"
    }
}

#Preview { AuroraRingTimer() }


import SwiftUI
import Combine

/// Shared countdown engine driving all four timer designs.
final class PomodoroEngine: ObservableObject {

    @Published var totalSeconds: TimeInterval
    @Published var remaining: TimeInterval
    @Published var isRunning: Bool = false

    private var ticker: AnyCancellable?

    init(minutes: Double = 25) {
        let secs = minutes * 60
        self.totalSeconds = secs
        self.remaining = secs
    }

    /// 0 → 1 as time elapses.
    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return min(1, max(0, 1 - remaining / totalSeconds))
    }

    var elapsed: TimeInterval { totalSeconds - remaining }

    func start() {
        guard !isRunning, remaining > 0 else { return }
        isRunning = true
        ticker = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.remaining = max(0, self.remaining - 0.1)
                if self.remaining == 0 { self.pause() }
            }
    }

    func pause() {
        isRunning = false
        ticker?.cancel()
        ticker = nil
    }

    func toggle() { isRunning ? pause() : start() }

    func reset(minutes: Double? = nil) {
        pause()
        if let minutes { totalSeconds = minutes * 60 }
        remaining = totalSeconds
    }

    // MARK: - Formatting

    static func mmss(_ t: TimeInterval) -> String {
        let s = Int(t.rounded())
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    static func hmmss(_ t: TimeInterval) -> String {
        let s = Int(t.rounded())
        return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }
}
import SwiftUI

/// Design 2 — "Focus Dial"
/// iOS Bedtime-style dial: two draggable handles on a dark torus set the
/// focus session start and end, with a ribbed arc stretched between them
/// and a 24-hour clock face inside.
struct FocusDialTimer: View {

    /// Angles in degrees, 0° at the top, clockwise. 360° == 24 h.
    @State private var startAngle: Double = 330   // 22:00
    @State private var endAngle: Double = 90      // 06:00

    private let ringWidth: CGFloat = 0.16          // relative to dial size

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * 0.92
            let ringW = side * ringWidth
            let radius = side / 2 - ringW / 2

            VStack(spacing: side * 0.06) {
                header

                ZStack {
                    // Torus
                    Circle()
                        .stroke(Color(white: 0.13), lineWidth: ringW)
                        .frame(width: side - ringW, height: side - ringW)

                    // Ribbed selection arc
                    Circle()
                        .trim(from: 0, to: sweep / 360)
                        .stroke(
                            Color(white: 0.35),
                            style: StrokeStyle(lineWidth: ringW * 0.55,
                                               lineCap: .butt,
                                               dash: [2.5, 4.5])
                        )
                        .frame(width: side - ringW, height: side - ringW)
                        .rotationEffect(.degrees(startAngle - 90))

                    // Handles
                    handle(icon: "laptopcomputer", angle: startAngle,
                           radius: radius, side: side)
                    handle(icon: "cup.and.saucer.fill", angle: endAngle,
                           radius: radius, side: side)

                    // Inner clock face
                    clockFace(side: side - ringW * 2.4)
                }
                .frame(width: side, height: side)
                .background(Circle().fill(Color.black).padding(-side * 0.02))
                .contentShape(Circle())
                .gesture(dragGesture(radius: radius, side: side))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(white: 0.05).ignoresSafeArea())
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 60) {
            VStack(spacing: 2) {
                Text(timeString(for: startAngle))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Text("Focus start").font(.caption).foregroundStyle(.secondary)
            }
            VStack(spacing: 2) {
                Text(timeString(for: endAngle))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Text("Focus end").font(.caption).foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(.white)
    }

    // MARK: - Dial pieces

    private func handle(icon: String, angle: Double,
                        radius: CGFloat, side: CGFloat) -> some View {
        let rad = (angle - 90) * .pi / 180
        return ZStack {
            Circle()
                .fill(Color(white: 0.13))
                .frame(width: side * 0.13, height: side * 0.13)
            Image(systemName: icon)
                .font(.system(size: side * 0.05, weight: .semibold))
                .foregroundStyle(Color(white: 0.65))
        }
        .offset(x: radius * cos(rad), y: radius * sin(rad))
    }

    private func clockFace(side: CGFloat) -> some View {
        ZStack {
            Circle().fill(Color(white: 0.09))

            // Minute ticks
            ForEach(0..<96, id: \.self) { i in
                Rectangle()
                    .fill(Color.white.opacity(i % 8 == 0 ? 0.5 : 0.15))
                    .frame(width: 1, height: i % 8 == 0 ? side * 0.03 : side * 0.018)
                    .offset(y: -side * 0.47)
                    .rotationEffect(.degrees(Double(i) / 96 * 360))
            }

            // Hour numerals (24 h, every 2 h)
            ForEach(0..<12, id: \.self) { i in
                let hour = i * 2
                let angle = Double(hour) / 24 * 360
                Text("\(hour)")
                    .font(.system(size: side * 0.075,
                                  weight: hour % 6 == 0 ? .semibold : .regular,
                                  design: .rounded))
                    .foregroundStyle(hour % 6 == 0 ? .white : Color(white: 0.55))
                    .rotationEffect(.degrees(-angle))
                    .offset(y: -side * 0.38)
                    .rotationEffect(.degrees(angle))
            }

            Image(systemName: "sparkles")
                .foregroundStyle(Color.teal)
                .font(.system(size: side * 0.07))
                .offset(y: -side * 0.22)

            Image(systemName: "sun.max.fill")
                .foregroundStyle(Color.yellow)
                .font(.system(size: side * 0.07))
                .offset(y: side * 0.22)

            Text(durationString)
                .font(.system(size: side * 0.09, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(width: side, height: side)
    }

    // MARK: - Interaction

    private func dragGesture(radius: CGFloat, side: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let center = CGPoint(x: side / 2, y: side / 2)
                let v = CGVector(dx: value.location.x - center.x,
                                 dy: value.location.y - center.y)
                var deg = atan2(v.dy, v.dx) * 180 / .pi + 90
                if deg < 0 { deg += 360 }

                // Snap to 5-minute steps (360° == 1440 min)
                deg = (deg / 1.25).rounded() * 1.25

                if angularDistance(deg, startAngle) < angularDistance(deg, endAngle) {
                    startAngle = deg
                } else {
                    endAngle = deg
                }
            }
    }

    private func angularDistance(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }

    // MARK: - Math

    private var sweep: Double {
        (endAngle - startAngle + 360).truncatingRemainder(dividingBy: 360)
    }

    private func timeString(for angle: Double) -> String {
        let minutes = Int((angle / 360 * 1440).rounded())
        return String(format: "%02d:%02d", (minutes / 60) % 24, minutes % 60)
    }

    private var durationString: String {
        let mins = Int((sweep / 360 * 1440).rounded())
        return mins >= 60 ? "\(mins / 60) h \(mins % 60) min" : "\(mins) min"
    }
}

#Preview { FocusDialTimer() }

import SwiftUI

/// Design 4 — "Retro Mechanical"
/// Concentric machined rings engraved with second/minute scales, a
/// dot-matrix LED band across the middle, and a glowing play button hub.
/// The engraved rings counter-rotate as the timer runs.
struct RetroMechanicalTimer: View {

    @StateObject private var engine = PomodoroEngine(minutes: 25)

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * 1.15

            ZStack {
                Color(white: 0.06).ignoresSafeArea()

                ZStack {
                    // Outer machined ring: seconds 0–55
                    engravedRing(side: side,
                                 labels: stride(from: 0, through: 55, by: 5).map { "\($0)" },
                                 textSize: side * 0.030,
                                 rotation: -Double(engine.elapsed) * 6)      // 1 rev / min
                        .overlay(ringBevel(diameter: side * 0.70))

                    // Inner machined ring: minutes 0–55
                    Circle()
                        .fill(
                            RadialGradient(colors: [Color(white: 0.14), Color(white: 0.09)],
                                           center: .topLeading,
                                           startRadius: 0, endRadius: side * 0.5)
                        )
                        .frame(width: side * 0.68, height: side * 0.68)

                    engravedRing(side: side * 0.68,
                                 labels: stride(from: 0, through: 55, by: 5).map { "\($0)" },
                                 textSize: side * 0.026,
                                 rotation: -Double(engine.elapsed) * 0.1)    // 1 rev / hour

                    // Segment ticks between the rings
                    ForEach(0..<60, id: \.self) { i in
                        Rectangle()
                            .fill(Color(white: 0.30))
                            .frame(width: 1, height: side * 0.03)
                            .offset(y: -side * 0.345)
                            .rotationEffect(.degrees(Double(i) * 6))
                    }

                    // Hub with play/pause
                    hub(side: side)

                    // LED band
                    ledBand(side: side)
                }
                .frame(width: side, height: side)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Pieces

    private func engravedRing(side: CGFloat, labels: [String],
                              textSize: CGFloat, rotation: Double) -> some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(colors: [Color(white: 0.17), Color(white: 0.10)],
                                   center: .top, startRadius: 0, endRadius: side / 2)
                )

            ForEach(Array(labels.enumerated()), id: \.offset) { index, label in
                let angle = Double(index) / Double(labels.count) * 360
                Text(label)
                    .font(.system(size: textSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color(white: 0.42))
                    .shadow(color: .black.opacity(0.9), radius: 0, x: 0, y: 1)
                    .rotationEffect(.degrees(90))
                    .offset(y: -side * 0.44)
                    .rotationEffect(.degrees(angle))
            }
        }
        .frame(width: side, height: side)
        .rotationEffect(.degrees(rotation))
        .animation(.linear(duration: 0.1), value: rotation)
    }

    private func ringBevel(diameter: CGFloat) -> some View {
        Circle()
            .stroke(
                LinearGradient(colors: [Color.white.opacity(0.15), .black.opacity(0.6)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: 3
            )
            .frame(width: diameter, height: diameter)
    }

    private func hub(side: CGFloat) -> some View {
        Button(action: { engine.toggle() }) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(colors: [Color(white: 0.20), Color(white: 0.05)],
                                       center: .topLeading,
                                       startRadius: 0, endRadius: side * 0.18)
                    )
                    .overlay(Circle().stroke(Color(white: 0.28), lineWidth: 2))
                    .frame(width: side * 0.28, height: side * 0.28)
                    .shadow(color: .black.opacity(0.8), radius: 14)

                Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: side * 0.10, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(colors: [.white, Color(red: 0.45, green: 0.95, blue: 1.0)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: Color.cyan.opacity(0.8), radius: 10)
            }
        }
        .buttonStyle(.plain)
    }

    private func ledBand(side: CGFloat) -> some View {
        HStack {
            Spacer(minLength: side * 0.24)

            Text(PomodoroEngine.hmmss(engine.remaining))
                .font(.system(size: side * 0.085, weight: .bold, design: .monospaced))
                .kerning(side * 0.008)
                .foregroundStyle(Color(red: 0.75, green: 0.95, blue: 1.0))
                .shadow(color: Color.cyan.opacity(0.7), radius: 6)
                .monospacedDigit()
                .frame(maxWidth: .infinity)
                .padding(.vertical, side * 0.030)
                .background(
                    RoundedRectangle(cornerRadius: side * 0.02)
                        .fill(Color.black.opacity(0.85))
                        .overlay(
                            RoundedRectangle(cornerRadius: side * 0.02)
                                .stroke(
                                    LinearGradient(colors: [.white.opacity(0.12),
                                                            .black.opacity(0.7)],
                                                   startPoint: .top, endPoint: .bottom),
                                    lineWidth: 1.5
                                )
                        )
                        .shadow(color: .black.opacity(0.9), radius: 8, y: 4)
                )
                // Subtle dot-matrix texture over the digits
                .overlay(dotMatrixOverlay(side: side).allowsHitTesting(false))

            Spacer(minLength: side * 0.06)
        }
        .frame(width: side * 0.98)
        .onLongPressGesture { engine.reset() }
    }

    private func dotMatrixOverlay(side: CGFloat) -> some View {
        Canvas { context, size in
            let step: CGFloat = 3
            var y: CGFloat = 0
            while y < size.height {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)),
                             with: .color(.black.opacity(0.35)))
                y += step
            }
            var x: CGFloat = 0
            while x < size.width {
                context.fill(Path(CGRect(x: x, y: 0, width: 1, height: size.height)),
                             with: .color(.black.opacity(0.35)))
                x += step
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: side * 0.02))
    }
}

#Preview { RetroMechanicalTimer() }


import SwiftUI

/// Design 3 — "Minimal Arc"
/// A near-black disc ringed with fine ticks; the remaining time bleeds
/// away as a glowing red arc while an ultralight numeral sits dead center.
/// Tap to start/pause, drag around the dial to set the minutes.
struct MinimalArcTimer: View {

    @StateObject private var engine = PomodoroEngine(minutes: 24)

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * 0.9

            ZStack {
                Color.black.ignoresSafeArea()

                ZStack {
                    // Dial body
                    Circle()
                        .fill(
                            RadialGradient(colors: [Color(white: 0.10), Color(white: 0.05)],
                                           center: .center,
                                           startRadius: 0,
                                           endRadius: side / 2)
                        )
                        .overlay(
                            Circle().stroke(Color(white: 0.16), lineWidth: 1)
                        )

                    // Tick ring
                    ForEach(0..<72, id: \.self) { i in
                        Capsule()
                            .fill(Color(white: 0.35))
                            .frame(width: 2, height: side * 0.028)
                            .offset(y: -side * 0.465)
                            .rotationEffect(.degrees(Double(i) / 72 * 360))
                    }

                    // Remaining-time arc, melting away clockwise
                    Circle()
                        .trim(from: 0, to: CGFloat(1 - engine.progress))
                        .stroke(
                            AngularGradient(
                                colors: [Color.red.opacity(0.0),
                                         Color.red.opacity(0.85),
                                         Color(red: 1.0, green: 0.25, blue: 0.2)],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: side * 0.09, lineCap: .butt)
                        )
                        .frame(width: side * 0.92, height: side * 0.92)
                        .rotationEffect(.degrees(-90))
                        .blur(radius: 1.5)
                        .shadow(color: .red.opacity(0.5), radius: 12)
                        .animation(.linear(duration: 0.1), value: engine.progress)
                        .mask(Circle().stroke(lineWidth: side * 0.09)
                            .frame(width: side * 0.92, height: side * 0.92))

                    // Center numeral
                    VStack(spacing: 0) {
                        Text(PomodoroEngine.mmss(engine.remaining))
                            .font(.system(size: side * 0.17, weight: .ultraLight))
                            .foregroundStyle(.white.opacity(0.92))
                            .monospacedDigit()
                        Text("min")
                            .font(.system(size: side * 0.045, weight: .light))
                            .foregroundStyle(.white.opacity(0.55))
                            .offset(x: side * 0.10, y: -side * 0.02)
                    }
                }
                .frame(width: side, height: side)
                .contentShape(Circle())
                .onTapGesture { engine.toggle() }
                .gesture(setDurationGesture(side: side))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// Dragging around the dial (while paused) sets the session length.
    private func setDurationGesture(side: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !engine.isRunning else { return }
                let center = CGPoint(x: side / 2, y: side / 2)
                let v = CGVector(dx: value.location.x - center.x,
                                 dy: value.location.y - center.y)
                var deg = atan2(v.dy, v.dx) * 180 / .pi + 90
                if deg < 0 { deg += 360 }
                let minutes = max(1, (deg / 360 * 60).rounded())
                engine.reset(minutes: minutes)
            }
    }
}

#Preview { MinimalArcTimer() }


