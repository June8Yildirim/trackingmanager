//
//  DayCardView.swift
//  HabitTracking
//
//  The top of the Home "day page": the date set like a journal heading, the day's mood,
//  one tick per scheduled habit, and a date stamp once everything is done.
//

import SwiftUI

// MARK: - Journal palette

/// Paper and ink colors for the journal look. Surfaces stay near-neutral; habit colors are
/// softened toward ink so they read as pen colors rather than bright UI paint.
enum JournalPalette {
    static func paper(_ scheme: ColorScheme) -> Color { AppTheme.paper(scheme) }
    static func page(_ scheme: ColorScheme) -> Color { AppTheme.page(scheme) }

    /// Empty tick and track color.
    static func rule(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.14) : Color(hex: "#3B352C").opacity(0.14)
    }

    /// The stamp and other accent ink; darker in light mode so text on paper stays readable.
    static func stampInk(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#FF9F45") : Color(hex: "#B4530A")
    }

}

// MARK: - Day card

struct DayCardView: View {
    let date: Date
    let habits: [Habit]
    let completedIDs: Set<UUID>
    let mood: Mood?
    let isToday: Bool
    var onMoodTap: () -> Void = {}

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The mood last shown, so a newly logged one pops when Home comes back into view.
    @State private var lastShownMood: String?
    @State private var moodPopTrigger = 0

    private var doneCount: Int { habits.filter { completedIDs.contains($0.id) }.count }
    private var isAllDone: Bool { !habits.isEmpty && doneCount == habits.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(date, format: .dateTime.weekday(.wide))
                        .font(.system(size: 34, weight: .medium, design: .serif))
                        .foregroundStyle(.primary)
                    Text(date, format: .dateTime.month(.wide).day().year())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let mood {
                        // The day's mood as weather: "Sunny day · Happy"
                        Label {
                            Text("\(mood.moodType.weatherName) day · \(mood.displayName)")
                                .foregroundStyle(.primary)
                        } icon: {
                            Image(systemName: mood.moodType.weatherSymbol)
                                .foregroundStyle(mood.displayColor)
                        }
                        .font(.footnote.weight(.medium))
                        .padding(.top, 4)
                        .transition(.opacity)

                        // A line for the day that fits its weather
                        Text(mood.moodType.weather.message(for: date))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .transition(.opacity)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 0)
                moodBadge
            }

            if !habits.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    tickStrip
                    Text(progressText)
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        // The stamp sits over the line's trailing end so it never changes the card's height.
                        .overlay(alignment: .trailing) {
                            if isAllDone {
                                stamp
                                    .transition(reduceMotion
                                                ? .opacity
                                                : .scale(scale: 1.4).combined(with: .opacity))
                            }
                        }
                }
            } else {
                Text("Nothing scheduled for this day")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        // Once a mood is logged, the day's page takes on a soft wash of its color
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(mood?.displayColor.opacity(colorScheme == .dark ? 0.16 : 0.13) ?? .clear)
                // The living sky: today's mood as a quiet weather scene behind the date
                .overlay {
                    if let mood {
                        MoodSkyView(weather: mood.moodType.weather, date: date,
                                    sunCenter: { size in CGPoint(x: size.width - 40, y: 40) },
                                    isAnimated: isToday)
                            .transition(.opacity)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.4), value: mood?.moodType)
        .padding(.vertical, 4)
        .onAppear(perform: checkForNewMood)
        .onChange(of: moodKey) { checkForNewMood() }
        .onChange(of: date) { lastShownMood = moodKey } // swiping days isn't "new"
        .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.25), value: isAllDone)
        .animation(reduceMotion ? nil : .snappy(duration: 0.25), value: doneCount)
        .animation(reduceMotion ? nil : .snappy(duration: 0.25), value: habits.count)
    }

    /// Identifies the mood shown for this day (date + type), or nil.
    private var moodKey: String? {
        mood.map { "\(date.timeIntervalSince1970)-\($0.moodType.rawValue)" }
    }

    /// Pops the mood badge when a mood was logged or changed for this day since it was last shown.
    private func checkForNewMood() {
        defer { lastShownMood = moodKey }
        guard let moodKey, moodKey != lastShownMood, lastShownMood != nil || isFreshLog else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(250))
            moodPopTrigger += 1
        }
    }

    /// A first mood for the day counts as new only if it was saved in the last minute.
    private var isFreshLog: Bool {
        guard let mood else { return false }
        return Date().timeIntervalSince(mood.updatedAt ?? mood.createdAt) < 60
    }

    private var progressText: String {
        isAllDone ? "All \(habits.count) done" : "\(doneCount) of \(habits.count) done"
    }

    /// One tick per scheduled habit, inked in the habit's color once it's done.
    private var tickStrip: some View {
        HStack(spacing: 4) {
            ForEach(habits) { habit in
                Capsule()
                    .fill(completedIDs.contains(habit.id)
                          ? habit.swiftUIColor
                          : habit.swiftUIColor.opacity(0.2))
                    .frame(height: 6)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.1, anchor: .leading).combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? nil : .snappy(duration: 0.35), value: habits.map(\.id))
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var moodBadge: some View {
        if let mood {
            Button(action: onMoodTap) {
                Text(mood.displayEmoji)
                    .font(.system(size: 26))
                    .frame(width: 48, height: 48)
                    .background(mood.displayColor.opacity(0.22), in: Circle())
                    .overlay(Circle().strokeBorder(mood.displayColor.opacity(0.5), lineWidth: 1))
            }
            .buttonStyle(PressScaleButtonStyle())
            .disabled(!isToday)
            .moodPop(trigger: moodPopTrigger, color: mood.displayColor, ringSize: 48)
            .accessibilityLabel("Mood: \(mood.displayName)")
        } else if isToday {
            Button(action: onMoodTap) {
                Image(systemName: "face.smiling")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 48, height: 48)
                    .overlay(Circle().strokeBorder(JournalPalette.rule(colorScheme),
                                                   style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])))
            }
            .buttonStyle(PressScaleButtonStyle())
            .accessibilityLabel("Log today's mood")
        }
    }

    /// A small rubber stamp: the signature mark for a fully kept day.
    private var stamp: some View {
        VStack(spacing: 0) {
            Text("All done")
                .font(.system(.caption, design: .serif).weight(.semibold))
            Text(date, format: .dateTime.month(.abbreviated).day())
                .font(.system(.caption2, design: .serif))
        }
        .foregroundStyle(JournalPalette.stampInk(colorScheme))
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .overlay(RoundedRectangle(cornerRadius: 6)
            .strokeBorder(JournalPalette.stampInk(colorScheme), lineWidth: 1.5))
        .rotationEffect(.degrees(-6))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("All habits done")
    }
}

// MARK: - Tally marks

/// Small marks to fill in for counted habits, e.g. 8 glasses → 8 marks.
struct TallyMarks: View {
    let value: Int
    let target: Int
    let ink: Color

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<max(1, target), id: \.self) { index in
                Capsule()
                    .fill(index < value ? ink : ink.opacity(0.2))
                    .frame(width: 4, height: 12)
            }
        }
        .accessibilityHidden(true)
    }
}

/// A thin progress line for timed habits and large targets.
struct InkProgressLine: View {
    let fraction: Double
    let ink: Color

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Capsule()
            .fill(ink.opacity(0.2))
            .frame(width: 64, height: 4)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(ink)
                    .frame(width: 64 * min(1, max(0, fraction)), height: 4)
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Mood pop

/// Played when a mood is logged: the content springs in (0.6 → 1.15 → 1) while a ring in
/// the mood's color ripples outward and fades, with a success haptic.
/// Reduce Motion: a short fade instead, haptic kept.
private struct MoodPopModifier: ViewModifier {
    let trigger: Int
    let color: Color
    var ringSize: CGFloat = 40

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Ripple {
        var scale: CGFloat = 1
        var opacity: Double = 0
    }

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: 1.0, trigger: trigger) { [reduceMotion] view, scale in
                view
                    .scaleEffect(reduceMotion ? 1 : scale)
                    .opacity(reduceMotion ? min(1, 0.4 + (scale - 0.6) * 1.5) : 1)
            } keyframes: { _ in
                KeyframeTrack {
                    MoveKeyframe(0.6)
                    SpringKeyframe(1.15, duration: 0.22, spring: .bouncy)
                    SpringKeyframe(1.0, duration: 0.3, spring: .smooth)
                }
            }
            .background {
                if !reduceMotion {
                    Circle()
                        .strokeBorder(color, lineWidth: 2)
                        .frame(width: ringSize, height: ringSize)
                        .keyframeAnimator(initialValue: Ripple(), trigger: trigger) { ring, r in
                            ring.scaleEffect(r.scale).opacity(r.opacity)
                        } keyframes: { _ in
                            KeyframeTrack(\.scale) {
                                MoveKeyframe(0.8)
                                CubicKeyframe(1.7, duration: 0.55)
                            }
                            KeyframeTrack(\.opacity) {
                                MoveKeyframe(0.9)
                                CubicKeyframe(0, duration: 0.55)
                            }
                        }
                        .allowsHitTesting(false)
                }
            }
            .sensoryFeedback(.success, trigger: trigger)
    }
}

extension View {
    /// Pops the view and ripples a ring in `color` each time `trigger` changes.
    func moodPop(trigger: Int, color: Color, ringSize: CGFloat = 40) -> some View {
        modifier(MoodPopModifier(trigger: trigger, color: color, ringSize: ringSize))
    }
}
