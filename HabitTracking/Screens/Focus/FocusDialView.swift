//
//  FocusDialView.swift
//  HabitTracking
//
//  The focus timer's dial — inner ring: hours, middle ring: minutes, outer ring: seconds.
//  Drag any ring to rotate it; the value at the 3-o'clock marker is the selection.
//  It only shows a time and reports what the user does; `FocusSession` owns the timer.
//

import SwiftUI

struct FocusDialView: View {
    /// Seconds to show: the set length, or what's left while running.
    let seconds: Int
    /// Share of the phase still to run (0...1), drawn as an arc around the rim; nil hides it.
    let progress: Double?
    let isRunning: Bool
    /// False during breaks: the rings show the time but can't be turned.
    let isAdjustable: Bool
    var tint: Color?
    var hoursMax = 24
    /// The user started turning a ring (pause a running timer here).
    var onBeginAdjusting: () -> Void = {}
    /// The user set a new length, in seconds.
    var onSet: (Int) -> Void = { _ in }
    var onPlayPause: () -> Void = {}
    var onTapReadout: () -> Void = {}

    @Environment(\.colorScheme) private var colorScheme
    @State private var hours = 0
    @State private var minutes = 25
    @State private var secs = 0
    // Continuous ring rotations, degrees. value = mod(round(-rot/step), count)
    @State private var rotH: Double = 0
    @State private var rotM: Double = 0
    @State private var rotS: Double = 0
    @State private var lastAngle: [Ring: Double] = [:]
    @State private var isDragging = false
    /// Bumped each time a ring passes a number while dragging, for the haptic tick.
    @State private var detentTick = 0

    private enum Ring { case hours, minutes, seconds }

    private var palette: FocusDialPalette { FocusDialPalette(scheme: colorScheme) }
    private var accent: Color { tint ?? palette.accent }
    private var shownTotal: Int { hours * 3600 + minutes * 60 + secs }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let c = size / 2
            ZStack {
                // Plates
                Circle().fill(palette.plateOuter)
                Circle().fill(palette.plateMiddle).frame(width: size * 0.80)
                Circle().fill(palette.plateInner).frame(width: size * 0.62)
                // Time left, around the rim
                if let progress {
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(accent, style: StrokeStyle(lineWidth: size * 0.014, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: size * 0.985, height: size * 0.985)
                        .shadow(color: accent.opacity(0.5), radius: 4)
                        .animation(.linear(duration: 1), value: progress)
                }
                // Rings
                ring(.seconds, count: 60, labelEvery: 1, radius: c * 0.89, rotation: rotS, fontSize: size * 0.020)
                ring(.minutes, count: 60, labelEvery: 5, radius: c * 0.70, rotation: rotM, fontSize: size * 0.030)
                ring(.hours, count: hoursMax, labelEvery: 1, radius: c * 0.51, rotation: rotH, fontSize: size * 0.036)
                // Hub
                Circle().fill(palette.hubRing).frame(width: size * 0.40)
                Circle().fill(palette.hub).frame(width: size * 0.33)
                readout(size: size)
                playButton(size: size)
            }
            .frame(width: size, height: size)
            .contentShape(Circle())
            .gesture(dragGesture(center: CGPoint(x: c, y: c), radius: c), including: isAdjustable ? .all : .subviews)
            .accessibilityRepresentation { accessibilityControls }
        }
        .aspectRatio(1, contentMode: .fit)
        .sensoryFeedback(.selection, trigger: detentTick)
        .onAppear { show(seconds, animated: false) }
        .onChange(of: seconds) { _, newValue in
            if !isDragging { show(newValue) }
        }
    }

    // MARK: rings

    private func ring(_ ring: Ring, count: Int, labelEvery: Int, radius: CGFloat, rotation: Double, fontSize: CGFloat) -> some View {
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                let angle = Double(i) * 360.0 / Double(count)
                let major = i % 5 == 0 || ring == .hours
                VStack(spacing: 2) {
                    Rectangle()
                        .fill(major ? palette.tickMajor : palette.tickMinor)
                        .frame(width: major ? 2 : 1, height: 8)
                    if i % labelEvery == 0 {
                        Text("\(i)")
                            .font(.system(size: fontSize, weight: .light))
                            .foregroundStyle(major ? palette.labelMajor : palette.labelMinor)
                    }
                    Spacer()
                }
                .frame(height: radius)
                .offset(y: -radius / 2)
                .rotationEffect(.degrees(angle + 90)) // 0 sits at 3 o'clock
            }
        }
        .rotationEffect(.degrees(rotation))
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: rotation)
    }

    // MARK: readout

    /// The time bar. Tap it to type a time instead of turning the rings.
    private func readout(size: CGFloat) -> some View {
        Button(action: onTapReadout) {
            HStack(spacing: 2) {
                Text("\(hours)").monoDigits(size, color: palette.digits)
                Text(":").monoDigits(size * 0.8, color: palette.digits).opacity(0.7)
                Text(String(format: "%02d", minutes)).monoDigits(size, color: palette.digits)
                Text(":").monoDigits(size * 0.8, color: palette.digits).opacity(0.7)
                Text(String(format: "%02d", secs)).monoDigits(size, color: palette.digits)
            }
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .frame(height: size * 0.14)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(colors: palette.readout, startPoint: .top, endPoint: .bottom))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.readoutStroke, lineWidth: 1))
                    .shadow(color: palette.shadow, radius: 14, y: 8)
            )
        }
        .buttonStyle(.plain)
        .padding(.leading, size * 0.46)
        .offset(x: size * 0.02)
    }

    // MARK: play button

    private func playButton(size: CGFloat) -> some View {
        Button(action: onPlayPause) {
            ZStack {
                Circle()
                    .fill(RadialGradient(colors: palette.button, center: .init(x: 0.4, y: 0.34),
                                         startRadius: 0, endRadius: size * 0.14))
                    .shadow(color: palette.shadow, radius: 12, y: 8)
                if isRunning {
                    HStack(spacing: size * 0.020) {
                        RoundedRectangle(cornerRadius: 2).frame(width: size * 0.022, height: size * 0.075)
                        RoundedRectangle(cornerRadius: 2).frame(width: size * 0.022, height: size * 0.075)
                    }
                    .foregroundStyle(accent)
                    .shadow(color: palette.glow(accent), radius: 10)
                } else {
                    Triangle()
                        .fill(accent)
                        .frame(width: size * 0.065, height: size * 0.085)
                        .offset(x: size * 0.008)
                        .shadow(color: palette.glow(accent), radius: 10)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(width: size * 0.24, height: size * 0.24)
    }

    // MARK: accessibility

    /// What VoiceOver gets instead of the dial: one adjustable control per ring, plus the buttons.
    @ViewBuilder
    private var accessibilityControls: some View {
        VStack {
            if isAdjustable {
                Stepper("Hours", value: ringBinding(\.hours, unit: 3600), in: 0...(hoursMax - 1))
                    .accessibilityValue("\(hours) hours")
                Stepper("Minutes", value: ringBinding(\.minutes, unit: 60), in: 0...59)
                    .accessibilityValue("\(minutes) minutes")
                Stepper("Seconds", value: ringBinding(\.secs, unit: 1), in: 0...59)
                    .accessibilityValue("\(secs) seconds")
            } else {
                Text("\(hours) hours \(minutes) minutes \(secs) seconds left")
            }
            Button(isRunning ? "Pause" : "Start", action: onPlayPause)
            if isAdjustable {
                Button("Type a time", action: onTapReadout)
            }
        }
    }

    /// Changing one ring from VoiceOver works like turning it.
    private func ringBinding(_ keyPath: KeyPath<FocusDialView, Int>, unit: Int) -> Binding<Int> {
        Binding(
            get: { self[keyPath: keyPath] },
            set: { newValue in
                let total = min(max(0, shownTotal + (newValue - self[keyPath: keyPath]) * unit), hoursMax * 3600 - 1)
                onBeginAdjusting()
                show(total)
                onSet(total)
            }
        )
    }

    // MARK: showing a time

    /// Shows a number of seconds on the readout and turns the rings to match.
    private func show(_ total: Int, animated: Bool = true) {
        hours = total / 3600
        minutes = (total % 3600) / 60
        secs = total % 60
        let stepH = 360.0 / Double(hoursMax)
        let update = {
            rotH += shortestDelta(to: -Double(hours) * stepH, from: rotH)
            rotM += shortestDelta(to: -Double(minutes) * 6, from: rotM)
            rotS += shortestDelta(to: -Double(secs) * 6, from: rotS)
        }
        if animated {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85), update)
        } else {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction, update)
        }
    }

    private func shortestDelta(to target: Double, from current: Double) -> Double {
        ((target - current).truncatingRemainder(dividingBy: 360) + 540)
            .truncatingRemainder(dividingBy: 360) - 180
    }

    // MARK: gesture

    private func dragGesture(center: CGPoint, radius: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { g in
                if !isDragging {
                    isDragging = true
                    onBeginAdjusting()
                }
                let r = hypot(g.location.x - center.x, g.location.y - center.y) / radius
                let ring: Ring = r > 0.80 ? .seconds : (r > 0.60 ? .minutes : .hours)
                let a = Angle(radians: atan2(g.location.y - center.y, g.location.x - center.x)).degrees
                defer { lastAngle[ring] = a }
                guard let last = lastAngle[ring], g.translation != .zero else { return }
                var d = a - last
                d = (d + 540).truncatingRemainder(dividingBy: 360) - 180
                apply(ring: ring, delta: d)
            }
            .onEnded { _ in
                lastAngle.removeAll()
                snapAll()
                isDragging = false
                // Only a changed time counts as a new length (a paused session survives a nudge)
                if shownTotal != seconds { onSet(shownTotal) }
            }
    }

    private func apply(ring: Ring, delta: Double) {
        switch ring {
        case .hours:   rotH += delta
        case .minutes: rotM += delta
        case .seconds: rotS += delta
        }
        syncValues()
    }

    private func snapAll() {
        let stepH = 360.0 / Double(hoursMax)
        rotH = (rotH / stepH).rounded() * stepH
        rotM = (rotM / 6).rounded() * 6
        rotS = (rotS / 6).rounded() * 6
        syncValues()
    }

    /// Reads the values off the rings, with a haptic tick whenever one moves to a new number.
    private func syncValues() {
        let stepH = 360.0 / Double(hoursMax)
        let h = mod(Int((-rotH / stepH).rounded()), hoursMax)
        let m = mod(Int((-rotM / 6).rounded()), 60)
        let s = mod(Int((-rotS / 6).rounded()), 60)
        if (h, m, s) != (hours, minutes, secs) { detentTick += 1 }
        hours = h
        minutes = m
        secs = s
    }

    private func mod(_ x: Int, _ n: Int) -> Int { ((x % n) + n) % n }
}

// MARK: - Colours

/// Dial colours for light and dark mode.
struct FocusDialPalette {
    let scheme: ColorScheme
    private var dark: Bool { scheme == .dark }

    var plateOuter: Color  { Color(white: dark ? 0.13 : 0.90) }
    var plateMiddle: Color { Color(white: dark ? 0.11 : 0.86) }
    var plateInner: Color  { Color(white: dark ? 0.14 : 0.93) }
    var hubRing: Color     { Color(white: dark ? 0.16 : 0.96) }
    var hub: Color         { Color(white: dark ? 0.05 : 0.84) }
    var tickMajor: Color   { Color(white: dark ? 0.55 : 0.38) }
    var tickMinor: Color   { Color(white: dark ? 0.30 : 0.68) }
    var labelMajor: Color  { Color(white: dark ? 0.68 : 0.28) }
    var labelMinor: Color  { Color(white: dark ? 0.42 : 0.55) }
    var readout: [Color]   { dark ? [Color(white: 0.09), Color(white: 0.04)] : [Color(white: 1.0), Color(white: 0.94)] }
    var readoutStroke: Color { Color(white: dark ? 0.22 : 0.78) }
    var digits: Color      { Color(white: dark ? 0.93 : 0.12) }
    var button: [Color]    { dark ? [Color(white: 0.18), Color(white: 0.07)] : [Color(white: 1.0), Color(white: 0.88)] }
    var shadow: Color      { .black.opacity(dark ? 0.55 : 0.18) }
    var chip: Color        { Color(white: dark ? 0.15 : 0.88) }
    /// Cyan on dark; a deeper blue on light so it stays readable.
    var accent: Color { dark ? Color(red: 0.56, green: 0.89, blue: 1.0) : Color(red: 0.0, green: 0.48, blue: 0.75) }
    /// Green for breaks.
    var breakTint: Color { dark ? Color(red: 0.49, green: 0.88, blue: 0.58) : Color(red: 0.13, green: 0.58, blue: 0.29) }
    func glow(_ color: Color) -> Color { dark ? color : color.opacity(0.35) }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

private extension Text {
    func monoDigits(_ size: CGFloat, color: Color) -> some View {
        self.font(.system(size: size * 0.075, weight: .heavy, design: .monospaced))
            .foregroundStyle(color)
            .shadow(color: color.opacity(0.25), radius: 6)
    }
}
