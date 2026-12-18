//
//  LiquidTabBar.swift
//  HabitTracking
//
//  The app's custom tab bar: a floating glass bar whose top edge swells into a notch under
//  the selected tab, which rises into a glass bubble. The notch flows to the new tab when
//  you switch. While a Focus session runs, a mini timer docks above the bar.
//

import SwiftUI
import UIKit

struct LiquidTabItem: Identifiable {
    let tag: Int
    let title: String
    let icon: String
    let selectedIcon: String
    var id: Int { tag }
}

struct LiquidTabBar: View {
    @Binding var selection: Int
    let items: [LiquidTabItem]
    var showsFocusTimer = false
    var accent: Color = .accent

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let barHeight: CGFloat = 54
    private static let bubbleSize: CGFloat = 40
    private static let timerHeight: CGFloat = 48
    private static let timerSpacing: CGFloat = 10
    private var barHeight: CGFloat { Self.barHeight }
    private var bubbleSize: CGFloat { Self.bubbleSize }
    /// Space between the bubble and its notch.
    private let notchGap: CGFloat = 4

    /// The tab the notch and bubble are on. Follows `selection` with a sliding animation.
    @State private var shownTag: Int?
    /// 1 = bubble full size and notch fully open; lower while sliding between tabs.
    @State private var rise: CGFloat = 1

    private var bubbleRadius: CGFloat { bubbleSize / 2 }
    private var notchRadius: CGFloat { bubbleRadius + notchGap }

    private static var windowBottomInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.bottom ?? 0
    }

    private static var bottomPadding: CGFloat { max(windowBottomInset - 26, 4) }

    /// How far up from the screen's bottom edge the bar (and the Focus timer, when shown)
    /// reaches. Screens keep their content above this; see `tabBarSpace(showsFocusTimer:)`.
    static func occupiedHeight(showsFocusTimer: Bool) -> CGFloat {
        bottomPadding + barHeight + bubbleSize / 2 + (showsFocusTimer ? timerHeight + timerSpacing : 0)
    }

    private var shownIndex: Int {
        let tag = shownTag ?? selection
        return items.firstIndex { $0.tag == tag } ?? 0
    }

    var body: some View {
        VStack(spacing: Self.timerSpacing) {
            if showsFocusTimer {
                FocusMiniBar()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            bar
        }
        .padding(.horizontal, 14)
        // The app's root ignores safe areas, so lift the bar clear of the home indicator here
        .padding(.bottom, Self.bottomPadding)
        .frame(maxWidth: 560)
        .animation(.snappy, value: showsFocusTimer)
        .onChange(of: selection) { _, newValue in
            switchTo(newValue)
        }
    }

    /// Slide the bubble and its notch to the new tab. On the way the bubble shrinks and the
    /// notch grows shallow, then both swell back as it lands.
    private func switchTo(_ tag: Int) {
        guard tag != shownTag else { return }
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.2)) { shownTag = tag; rise = 1 }
            return
        }
        // Distance sets how far it shrinks: a hop next door barely dips, a long slide dips more
        let from = shownIndex
        let to = items.firstIndex { $0.tag == tag } ?? from
        let distance = CGFloat(abs(to - from))
        withAnimation(.spring(response: 0.42 + 0.03 * distance, dampingFraction: 0.78)) {
            shownTag = tag
        }
        withAnimation(.easeOut(duration: 0.16)) {
            rise = max(0.45, 0.75 - 0.1 * distance)
        } completion: {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.6)) {
                rise = 1
            }
        }
    }

    private var bar: some View {
        GeometryReader { geo in
            let inset: CGFloat = 8
            let slot = (geo.size.width - inset * 2) / CGFloat(max(items.count, 1))
            let center = inset + slot * (CGFloat(shownIndex) + 0.5)
            let shape = NotchedBarShape(notchCenter: center,
                                        notchDepth: notchRadius * rise,
                                        notchRadius: notchRadius,
                                        top: bubbleRadius)

            ZStack(alignment: .topLeading) {
                glass(shape)

                // Tab icons along the bar; the shown tab's icon lives in the bubble instead
                HStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        let inBubble = index == shownIndex && rise > 0.4
                        Button {
                            selection = item.tag
                        } label: {
                            Image(systemName: item.icon)
                                .font(.system(size: 19, weight: .medium))
                                .foregroundStyle(Color.primary.opacity(0.6))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .contentShape(Rectangle())
                                .opacity(inBubble ? 0 : 1)
                                .animation(.easeOut(duration: 0.12), value: inBubble)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.title)
                        .accessibilityAddTraits(item.tag == selection ? [.isButton, .isSelected] : .isButton)
                    }
                }
                .padding(.horizontal, inset)
                .frame(height: barHeight)
                .offset(y: bubbleRadius)

                // The bubble sits on the bar's top edge; it sinks into the bar as `rise` falls
                bubble
                    .scaleEffect(0.3 + 0.7 * rise)
                    .opacity(rise < 0.05 ? 0 : 1)
                    .position(x: center, y: bubbleRadius + (1 - rise) * notchRadius * 0.8)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: barHeight + bubbleRadius)
        .sensoryFeedback(.selection, trigger: selection)
        .onAppear { if shownTag == nil { shownTag = selection } }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Tab bar")
    }

    @ViewBuilder
    private func glass(_ shape: NotchedBarShape) -> some View {
        // Light mode gets a faint dark rim as well, so the notch shows over light content
        let edge = colorScheme == .dark
            ? LinearGradient(colors: [Color.white.opacity(0.32), Color.white.opacity(0.06)],
                             startPoint: .top, endPoint: .bottom)
            : LinearGradient(colors: [Color.black.opacity(0.16), Color.black.opacity(0.06)],
                             startPoint: .top, endPoint: .bottom)
        let shadow = Color.black.opacity(colorScheme == .dark ? 0.45 : 0.12)
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(.regular, in: shape)
                .overlay { shape.stroke(edge, lineWidth: 1) }
                .shadow(color: shadow, radius: 18, y: 8)
        } else {
            shape.fill(.ultraThinMaterial)
                .overlay { shape.stroke(edge, lineWidth: 1) }
                .shadow(color: shadow, radius: 18, y: 8)
        }
    }

    private var bubble: some View {
        let item = items[shownIndex]
        return ZStack {
            Circle()
                .fill(colorScheme == .dark ? Color(white: 0.12) : Color(white: 0.16))
            Circle()
                .fill(LinearGradient(colors: [Color.white.opacity(0.14), .clear],
                                     startPoint: .top, endPoint: .center))
            Circle()
                .strokeBorder(LinearGradient(colors: [Color.white.opacity(0.45), Color.white.opacity(0.08)],
                                             startPoint: .top, endPoint: .bottom), lineWidth: 1)
            Image(systemName: item.selectedIcon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(accent)
                .shadow(color: accent.opacity(0.55), radius: 5)
        }
        .frame(width: bubbleSize, height: bubbleSize)
        .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
    }
}

// MARK: - Keeping content clear of the bar

extension View {
    /// Reserves room at the bottom of a tab's screen so its last rows scroll clear of the
    /// floating tab bar. Applied to each tab's root in `MainTabView`.
    func tabBarSpace(showsFocusTimer: Bool) -> some View {
        modifier(TabBarSpace(showsFocusTimer: showsFocusTimer))
    }
}

/// The page color behind the floating bar, fading in just above it, so scrolled content
/// disappears before it reaches the bar instead of showing around and under it.
struct TabBarBackdrop: View {
    var showsFocusTimer: Bool
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let paper = AppTheme.paper(colorScheme)
        let solid = LiquidTabBar.occupiedHeight(showsFocusTimer: showsFocusTimer) - 16
        let fade: CGFloat = 36
        VStack(spacing: 0) {
            LinearGradient(colors: [paper.opacity(0), paper.opacity(0.85)], startPoint: .top, endPoint: .bottom)
                .frame(height: fade)
            paper.frame(height: max(solid, 0))
        }
        .frame(maxWidth: .infinity)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .animation(.snappy, value: showsFocusTimer)
    }
}

private struct TabBarSpace: ViewModifier {
    let showsFocusTimer: Bool

    func body(content: Content) -> some View {
        GeometryReader { proxy in
            // The screen may already have a bottom safe area (the home indicator); only add the rest
            let needed = LiquidTabBar.occupiedHeight(showsFocusTimer: showsFocusTimer) + 12
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear
                        .frame(height: max(0, needed - proxy.safeAreaInsets.bottom))
                        .allowsHitTesting(false)
                }
        }
    }
}

// MARK: - Shape

/// A rounded bar with a round notch cut into its top edge at `notchCenter`, blended in with
/// soft shoulders. `notchDepth` 0 = flat bar. Both animate, so the notch closes and reopens.
struct NotchedBarShape: Shape {
    var notchCenter: CGFloat
    var notchDepth: CGFloat
    var notchRadius: CGFloat
    /// Where the bar's top edge is, measured down from the shape's top (room for the bubble).
    var top: CGFloat
    var cornerRadius: CGFloat = 24
    var shoulder: CGFloat = 12

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(notchCenter, notchDepth) }
        set { notchCenter = newValue.first; notchDepth = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let r = min(cornerRadius, (h - top) / 2)
        let depth = max(0, notchDepth)
        let half = notchRadius + shoulder          // notch width from centre to where it meets the edge
        let left = notchCenter - half
        let right = notchCenter + half

        var p = Path()
        p.move(to: CGPoint(x: 0, y: top + r))
        p.addArc(tangent1End: CGPoint(x: 0, y: top), tangent2End: CGPoint(x: w, y: top),
                 radius: min(r, max(left, 0)))
        if depth > 0.5 {
            p.addLine(to: CGPoint(x: max(left, 0), y: top))
            // Down the left shoulder to the bottom of the cradle…
            p.addCurve(to: CGPoint(x: notchCenter, y: top + depth),
                       control1: CGPoint(x: left + shoulder * 1.2, y: top),
                       control2: CGPoint(x: notchCenter - notchRadius * 1.05, y: top + depth))
            // …and back up the right shoulder
            p.addCurve(to: CGPoint(x: min(right, w), y: top),
                       control1: CGPoint(x: notchCenter + notchRadius * 1.05, y: top + depth),
                       control2: CGPoint(x: right - shoulder * 1.2, y: top))
        }
        p.addArc(tangent1End: CGPoint(x: w, y: top), tangent2End: CGPoint(x: w, y: h),
                 radius: min(r, max(w - right, 0)))
        p.addArc(tangent1End: CGPoint(x: w, y: h), tangent2End: CGPoint(x: 0, y: h), radius: r)
        p.addArc(tangent1End: CGPoint(x: 0, y: h), tangent2End: CGPoint(x: 0, y: top), radius: r)
        p.closeSubpath()
        return p
    }
}

// MARK: - Focus mini timer

/// The running Focus session docked above the tab bar: what it's for, time left, and
/// pause / resume. Tapping it opens the Focus tab.
struct FocusMiniBar: View {
    private let session = FocusSession.shared
    @Environment(\.colorScheme) private var colorScheme

    private var title: String {
        session.phase == .focus ? (session.focusHabit?.name ?? "Focus") : session.phase.title
    }

    var body: some View {
        HStack(spacing: 10) {
            Button {
                AppRouter.shared.openFocusTimer()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: session.phase == .focus ? (session.focusHabit?.icon ?? "timer") : session.phase.icon)
                        .foregroundStyle(session.phase == .focus ? Color.accent : Color.purple)
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    countdown
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                        .foregroundStyle(session.isPaused ? .secondary : .primary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(title), \(session.isPaused ? "paused" : "running"). Open Focus")

            Button {
                if session.isPaused { session.start() } else { session.pause() }
            } label: {
                Image(systemName: session.isPaused ? "play.fill" : "pause.fill")
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(session.isPaused ? "Resume" : "Pause")
        }
        .padding(.leading, 16)
        .padding(.trailing, 6)
        .frame(height: 48) // LiquidTabBar.timerHeight
        .background { capsuleGlass }
    }

    @ViewBuilder
    private var capsuleGlass: some View {
        if #available(iOS 26.0, *) {
            Color.clear.glassEffect(.regular, in: Capsule())
        } else {
            Capsule().fill(.ultraThinMaterial)
                .overlay { Capsule().stroke(Color.white.opacity(colorScheme == .dark ? 0.2 : 0.6), lineWidth: 1) }
        }
    }

    @ViewBuilder
    private var countdown: some View {
        if let end = session.endDate, end > Date() {
            Text(timerInterval: Date()...end, countsDown: true)
        } else {
            let seconds = session.remaining()
            Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
        }
    }
}

#Preview {
    @Previewable @State var tab = 0
    ZStack(alignment: .bottom) {
        LinearGradient(colors: [.orange.opacity(0.3), .black], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        LiquidTabBar(selection: $tab, items: [
            .init(tag: 0, title: "Home", icon: "house", selectedIcon: "house.fill"),
            .init(tag: 1, title: "Habits", icon: "square.stack", selectedIcon: "square.stack.fill"),
            .init(tag: 4, title: "Focus", icon: "timer", selectedIcon: "timer"),
            .init(tag: 2, title: "Mood", icon: "face.smiling", selectedIcon: "face.smiling.inverse"),
            .init(tag: 3, title: "Reports", icon: "chart.bar", selectedIcon: "chart.bar.fill"),
        ])
    }
}
