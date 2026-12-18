//
//  MoodSkyView.swift
//  HabitTracking
//
//  A small, quiet weather scene behind the date on Home, drawn from the day's mood:
//   sunny  → slow rays turning around the mood badge
//   bright → rays plus one cloud drifting past
//   cloudy → layered clouds moving slowly
//   dusky  → a few stars twinkling
//   rainy  → gentle rain falling
//
//  Drawn with Canvas (no views per particle) and only animated for today while the app is
//  active. Reduce Motion, past days and the background all get a still frame.
//

import SwiftUI

struct MoodSkyView: View {
    let weather: MoodWeather
    let date: Date
    /// Center of the mood badge, in this view's coordinates: the sun's rays turn around it.
    let sunCenter: (CGSize) -> CGPoint
    var isAnimated: Bool = true

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    private var paused: Bool { reduceMotion || !isAnimated || scenePhase != .active }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { context in
            // A still frame uses a fixed time so the scene looks composed, not frozen mid-move
            let time = paused ? 12.0 : context.date.timeIntervalSinceReferenceDate
            Canvas { canvas, size in
                switch weather {
                case .sunny:
                    drawRays(in: &canvas, size: size, time: time, count: 14, strength: 1)
                case .bright:
                    drawRays(in: &canvas, size: size, time: time, count: 10, strength: 0.7)
                    drawCloud(in: &canvas, size: size, time: time, lane: 0.22, speed: 7, scale: 1, seed: 1)
                case .cloudy:
                    drawCloud(in: &canvas, size: size, time: time, lane: 0.18, speed: 5, scale: 1.2, seed: 2)
                    drawCloud(in: &canvas, size: size, time: time, lane: 0.42, speed: 9, scale: 0.8, seed: 3)
                    drawCloud(in: &canvas, size: size, time: time, lane: 0.7, speed: 6, scale: 1, seed: 4)
                case .dusky:
                    drawStars(in: &canvas, size: size, time: time)
                case .rainy:
                    drawRain(in: &canvas, size: size, time: time)
                }
            }
        }
        // Weather lives on the right; it fades out toward the date and text on the left so they stay easy to read
        .mask {
            LinearGradient(stops: [.init(color: .black.opacity(0.08), location: 0),
                                   .init(color: .black.opacity(0.08), location: 0.35),
                                   .init(color: .black, location: 0.7)],
                           startPoint: .leading, endPoint: .trailing)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Sun

    private func drawRays(in canvas: inout GraphicsContext, size: CGSize, time: Double, count: Int, strength: Double) {
        let center = sunCenter(size)
        let rotation = Angle.degrees(time * 4)            // one turn every 90 seconds
        let pulse = 1 + 0.04 * sin(time * 0.8)
        let inner: CGFloat = 32, outer: CGFloat = 62 * pulse
        let color = weather.color.opacity(0.55 * strength)

        // Soft glow behind the badge
        let glow = Path(ellipseIn: CGRect(x: center.x - 46, y: center.y - 46, width: 92, height: 92))
        canvas.fill(glow, with: .radialGradient(
            Gradient(colors: [weather.color.opacity(0.35 * strength), weather.color.opacity(0)]),
            center: center, startRadius: 20, endRadius: 46))

        for index in 0..<count {
            let angle = rotation.radians + Double(index) / Double(count) * 2 * .pi
            let long = index.isMultiple(of: 2)
            let end = long ? outer : outer * 0.8
            var ray = Path()
            ray.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
            ray.addLine(to: CGPoint(x: center.x + cos(angle) * end, y: center.y + sin(angle) * end))
            canvas.stroke(ray, with: .color(color), style: StrokeStyle(lineWidth: long ? 2.5 : 1.5, lineCap: .round))
        }
    }

    // MARK: Clouds

    private func drawCloud(in canvas: inout GraphicsContext, size: CGSize, time: Double,
                           lane: CGFloat, speed: Double, scale: CGFloat, seed: Int) {
        let width = 74 * scale, height = 26 * scale
        let travel = size.width + width * 2
        let offset = Double(seed) * 97
        let x = CGFloat((time * speed + offset).truncatingRemainder(dividingBy: Double(travel))) - width
        let y = size.height * lane

        var cloud = Path()
        cloud.addEllipse(in: CGRect(x: x, y: y + height * 0.25, width: width, height: height * 0.75))
        cloud.addEllipse(in: CGRect(x: x + width * 0.18, y: y, width: width * 0.42, height: height * 0.8))
        cloud.addEllipse(in: CGRect(x: x + width * 0.45, y: y + height * 0.08, width: width * 0.36, height: height * 0.7))

        let fill = colorScheme == .dark ? Color.white.opacity(0.10) : Color.white.opacity(0.75)
        canvas.fill(cloud, with: .color(fill))
        canvas.stroke(cloud, with: .color(weather.color.opacity(0.25)), lineWidth: 1)
    }

    // MARK: Stars

    private func drawStars(in canvas: inout GraphicsContext, size: CGSize, time: Double) {
        var generator = SeededGenerator(seed: UInt64(Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 1))
        for index in 0..<16 {
            let x = CGFloat.random(in: 0.35...0.98, using: &generator) * size.width
            let y = CGFloat.random(in: 0.05...0.55, using: &generator) * size.height
            let radius = CGFloat.random(in: 1...2.2, using: &generator)
            let phase = Double(index) * 1.7
            let twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(time * 1.4 + phase))
            let star = Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
            canvas.fill(star, with: .color(weather.color.opacity(0.9 * twinkle)))
        }
    }

    // MARK: Rain

    private func drawRain(in canvas: inout GraphicsContext, size: CGSize, time: Double) {
        var generator = SeededGenerator(seed: 42)
        let color = weather.color.opacity(colorScheme == .dark ? 0.45 : 0.32)
        for _ in 0..<34 {
            let x = CGFloat.random(in: 0...1, using: &generator) * size.width
            let speed = Double.random(in: 70...110, using: &generator)
            let start = Double.random(in: 0...1, using: &generator) * Double(size.height + 30)
            let length = CGFloat.random(in: 8...14, using: &generator)
            let y = CGFloat((start + time * speed).truncatingRemainder(dividingBy: Double(size.height + 30))) - 15
            var drop = Path()
            drop.move(to: CGPoint(x: x, y: y))
            drop.addLine(to: CGPoint(x: x - length * 0.25, y: y + length))
            canvas.stroke(drop, with: .color(color), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
    }
}

/// A small deterministic random generator, so stars and rain land in the same places each frame.
private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E3779B97F4A7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

#Preview("Mood skies") {
    ScrollView {
        VStack(spacing: 16) {
            ForEach(MoodWeather.allCases, id: \.self) { weather in
                RoundedRectangle(cornerRadius: 20)
                    .fill(weather.color.opacity(0.13))
                    .overlay {
                        MoodSkyView(weather: weather, date: .now) { size in
                            CGPoint(x: size.width - 40, y: 40)
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        Text(weather.name).font(.system(size: 28, design: .serif)).padding()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .frame(height: 170)
            }
        }
        .padding()
    }
    .background(AppTheme.paper(.light))
}
