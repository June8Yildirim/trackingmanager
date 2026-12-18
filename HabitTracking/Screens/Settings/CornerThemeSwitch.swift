//
//  CornerThemeSwitch.swift
//  HabitTracking
//
//  The light/dark switch in Settings: a knob riding a track that bends around the top-right
//  corner of a preview card. Light = the knob on the top edge with a sun; dark = the knob
//  slides around the corner, down the side, and turns into a moon.
//

import SwiftUI

struct CornerThemeSwitch: View {
    @Binding var isDark: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The card's corner radius; the track follows it.
    var cornerRadius: CGFloat = 46
    /// Straight length of track on each side of the corner.
    var arm: CGFloat = 22
    var trackWidth: CGFloat = 34

    /// Where the knob is along the track: 0 = light end, 1 = dark end. Animated on its own,
    /// so the slide finishes before the app's theme flips (which redraws every screen).
    @State private var knob: CGFloat = 0
    @State private var isPressed = false
    @State private var isDragging = false
    /// Bumped on each toggle, so a slide that's been reversed mid-way doesn't commit.
    @State private var toggleID = 0

    private var knobSize: CGFloat { trackWidth - 6 }
    private var side: CGFloat { cornerRadius + arm + trackWidth / 2 }
    private var track: CornerTrack { CornerTrack(cornerRadius: cornerRadius, arm: arm, inset: trackWidth / 2) }
    private var frameSize: CGSize { CGSize(width: side, height: side) }

    /// Spring for the slide: settles in ~0.5 s with a little give at the end.
    private static let slide = Animation.spring(response: 0.5, dampingFraction: 0.78)

    var body: some View {
        ZStack(alignment: .topLeading) {
            TrackBody(track: track, width: trackWidth, darkness: knob)
            CornerKnob(progress: knob, size: knobSize, track: track, frame: frameSize,
                       pressed: isPressed || isDragging)
        }
        .frame(width: side, height: side)
        .contentShape(Rectangle())
        .gesture(dragGesture)
        .simultaneousGesture(pressGesture)
        .onAppear { knob = isDark ? 1 : 0 }
        #if DEBUG
        // Debug builds: `-demoThemeSwitch YES` flips the switch every 2 s (for checking the motion)
        .task {
            guard UserDefaults.standard.bool(forKey: "demoThemeSwitch") else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                slide(to: knob > 0.5 ? 0 : 1)
            }
        }
        #endif
        // Theme changed elsewhere (e.g. "Match iPhone setting"): follow it
        .onChange(of: isDark) { _, dark in
            guard !isDragging, (knob > 0.5) != dark else { return }
            withAnimation(reduceMotion ? nil : Self.slide) { knob = dark ? 1 : 0 }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isDark)
        .accessibilityElement()
        .accessibilityLabel("Dark mode")
        .accessibilityValue(isDark ? "On" : "Off")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { slide(to: knob > 0.5 ? 0 : 1) }
    }

    /// Touch-down feedback straight away; a release without a drag toggles.
    private var pressGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                if !isPressed { withAnimation(.easeOut(duration: 0.1)) { isPressed = true } }
            }
            .onEnded { value in
                withAnimation(.easeOut(duration: 0.15)) { isPressed = false }
                if hypot(value.translation.width, value.translation.height) < 6 {
                    slide(to: knob > 0.5 ? 0 : 1)
                }
            }
    }

    /// The knob follows the finger along the curve, then springs to the nearer end,
    /// pushed by how fast the finger was moving.
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                isDragging = true
                toggleID += 1
                knob = track.progress(nearest: value.location, in: frameSize)
            }
            .onEnded { value in
                isDragging = false
                let predicted = track.progress(nearest: value.predictedEndLocation, in: frameSize)
                slide(to: predicted > 0.5 ? 1 : 0)
            }
    }

    private func slide(to target: CGFloat) {
        toggleID += 1
        let id = toggleID
        let dark = target > 0.5
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.2)) { knob = target }
            isDark = dark
            return
        }
        withAnimation(Self.slide) {
            knob = target
        } completion: {
            // Only the latest slide commits; the theme flips once the knob has arrived
            guard id == toggleID, isDark != dark else { return }
            isDark = dark
        }
    }
}

/// The track, its colors blending from light to dark as the knob travels.
private struct TrackBody: View, Animatable {
    let track: CornerTrack
    let width: CGFloat
    var darkness: CGFloat

    var animatableData: CGFloat {
        get { darkness }
        set { darkness = newValue }
    }

    var body: some View {
        let stroke = StrokeStyle(lineWidth: width, lineCap: .round)
        ZStack {
            track.stroke(Color(white: 0.93), style: stroke)
            track.stroke(Color(white: 0.16), style: stroke).opacity(darkness)
            // Soft inner shadow along the top of the groove
            track
                .stroke(Color.black.opacity(0.1 + 0.4 * darkness), style: StrokeStyle(lineWidth: 1, lineCap: .round))
                .blur(radius: 1)
                .offset(y: 1)
                .mask(track.stroke(style: stroke))
        }
    }
}

/// The centreline of the track: along the top, around the corner, and down the right side.
struct CornerTrack: Shape {
    var cornerRadius: CGFloat
    var arm: CGFloat
    var inset: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let center = CGPoint(x: w - cornerRadius, y: cornerRadius)
        let arcR = cornerRadius - inset
        p.move(to: CGPoint(x: center.x - arm, y: center.y - arcR))
        p.addLine(to: CGPoint(x: center.x, y: center.y - arcR))
        p.addArc(center: center, radius: arcR, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: center.x + arcR, y: center.y + arm))
        return p
    }

    /// The point on the track nearest `location`, as 0…1 along it.
    func progress(nearest location: CGPoint, in size: CGSize) -> CGFloat {
        let center = CGPoint(x: size.width - cornerRadius, y: cornerRadius)
        let arcR = cornerRadius - inset
        let arcLength = .pi / 2 * arcR
        let total = arm * 2 + arcLength
        let d: CGFloat
        if location.x <= center.x && location.y <= center.y {
            d = min(max(location.x - (center.x - arm), 0), arm)                 // top arm
        } else if location.y >= center.y && location.x >= center.x {
            d = arm + arcLength + min(max(location.y - center.y, 0), arm)       // side arm
        } else {
            let angle = atan2(location.y - center.y, location.x - center.x)    // around the corner
            let clamped = min(max(angle, -.pi / 2), 0)
            d = arm + (clamped + .pi / 2) * arcR
        }
        return d / total
    }

    /// The point `t` (0…1) of the way along the track.
    func point(at t: CGFloat, in size: CGSize) -> CGPoint {
        let center = CGPoint(x: size.width - cornerRadius, y: cornerRadius)
        let arcR = cornerRadius - inset
        let arcLength = .pi / 2 * arcR
        let total = arm * 2 + arcLength
        var d = min(max(t, 0), 1) * total
        if d <= arm {
            return CGPoint(x: center.x - arm + d, y: center.y - arcR)
        }
        d -= arm
        if d <= arcLength {
            let angle = -CGFloat.pi / 2 + d / arcR
            return CGPoint(x: center.x + arcR * cos(angle), y: center.y + arcR * sin(angle))
        }
        d -= arcLength
        return CGPoint(x: center.x + arcR, y: center.y + d)
    }
}

/// The knob, placed along the track by an animatable `progress`, so it slides around the
/// corner rather than cutting across it. Its colors and icon blend as it goes.
private struct CornerKnob: View, Animatable {
    var progress: CGFloat
    let size: CGFloat
    let track: CornerTrack
    let frame: CGSize
    var pressed: Bool

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let point = track.point(at: progress, in: frame)
        let p = min(max(progress, 0), 1)
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color.white, Color(white: 0.9)], startPoint: .top, endPoint: .bottom))
            Circle()
                .fill(LinearGradient(colors: [Color(white: 0.32), Color(white: 0.2)], startPoint: .top, endPoint: .bottom))
                .opacity(p)
            Circle()
                .strokeBorder(Color.white.opacity(0.8 - 0.65 * p), lineWidth: 1)
            // The sun turns away and fades as the moon turns in
            Image(systemName: "sun.max.fill")
                .font(.system(size: size * 0.46, weight: .semibold))
                .foregroundStyle(Color.orange)
                .rotationEffect(.degrees(Double(p) * 120))
                .scaleEffect(1 - 0.4 * p)
                .opacity(Double(1 - p))
            Image(systemName: "moon.stars.fill")
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(Color(red: 0.75, green: 0.78, blue: 1))
                .rotationEffect(.degrees(Double(1 - p) * -60))
                .scaleEffect(0.6 + 0.4 * p)
                .opacity(Double(p))
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.22 + 0.33 * p), radius: 4, y: 2)
        .scaleEffect(pressed ? 0.9 : 1)
        .position(point)
    }
}

/// A small mock of the app on a card, with the switch on its top-right corner.
struct ThemePreviewCard: View {
    @Binding var isDark: Bool
    var cornerRadius: CGFloat = 46

    var body: some View {
        let bg = isDark ? Color(white: 0.11) : Color(white: 0.97)
        let ink = isDark ? Color.white : Color.black
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
                .fill(bg)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
                        .strokeBorder(ink.opacity(0.08), lineWidth: 1)
                )
                .shadow(color: .black.opacity(isDark ? 0.4 : 0.08), radius: 12, y: 6)
            VStack(alignment: .leading, spacing: 10) {
                Text(isDark ? "Dark" : "Light")
                    .font(.title2.bold())
                    .foregroundStyle(ink)
                    .contentTransition(.opacity)
                Text("Theme")
                    .font(.subheadline)
                    .foregroundStyle(ink.opacity(0.5))
                Spacer()
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill([Color.orange, Ink.teal.color, Ink.violet.color][i].opacity(0.8))
                            .frame(width: [54, 34, 44][i], height: 10)
                    }
                }
                ForEach(0..<2, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(ink.opacity(0.06))
                        .frame(height: 26)
                }
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)

            CornerThemeSwitch(isDark: $isDark, cornerRadius: cornerRadius)
        }
        .frame(height: 210)
    }
}

#Preview {
    @Previewable @State var dark = false
    ThemePreviewCard(isDark: $dark)
        .padding(30)
        .background(dark ? Color.black : Color(white: 0.9))
}
