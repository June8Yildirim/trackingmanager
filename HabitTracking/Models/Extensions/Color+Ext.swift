//
//  Color_Ext.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftUI
import UIKit

// Plain colour values, safe to read from any thread (the app target defaults to the main actor).
nonisolated extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // MARK: - Brand Colors
    
    static let yellow = Color(red: 0.965, green: 0.984, blue: 0.478)
    static let orange = Color(red: 1.0, green: 0.561, blue: 0.0)
    static let greenYellow = Color(red: 0.714, green: 0.961, blue: 0.0)
    static let yellowGreen = Color(red: 0.0, green: 1.0, blue: 0.612)
    static let cyan = Color(red: 0.0, green: 1.0, blue: 0.871)
    static let green = Color(red: 0.031, green: 0.796, blue: 0.0)
    static let teal = Color(red: 0.071, green: 0.6, blue: 0.565)
    static let pink = Color(red: 1.0, green: 0.176, blue: 0.820)
    static let purple = Color(red: 0.6, green: 0.161, blue: 0.918)
    
    // MARK: - Base Color Variables (Reusable)
      
    // Base Colors - Light Mode (Cool Slates)
     static let iceWhite = Color(hex: "#a6b5b5")         // Background
     static let slateLight1 = Color(hex: "#F1F5F9")      // Surface
     static let slateLight2 = Color(hex: "#E2E8F0")      // Elements
     static let slateLight3 = Color(hex: "#CBD5E1")      // Borders
     static let slateLight4 = Color(hex: "#94A3B8")      // Muted Icons

    // Base Colors - Dark Mode (Deep Midnight)
     static let midnight = Color(hex: "#3d4747")        // Deep Background
     static let midnightElevated = Color(hex: "#0F172A") // Card Surface
     static let midnightAlt = Color(hex: "#1E293B")      // Input Background
     static let midnightLighter = Color(hex: "#334155")   // Borders
     static let midnightMuted = Color(hex: "#475569")     // Subtle Details

    // Text Tones
     static let textPrimaryLight = Color(hex: "#0F172A")
     static let textSecondaryLight = Color(hex: "#64748B")
     static let textPrimaryDark = Color(hex: "#F8FAFC")
     static let textSecondaryDark = Color(hex: "#94A3B8")

    // Accent/System (Electric Indigo)
     static let indigoPrimary = Color(hex: "#6366F1")
     static let indigoBright = Color(hex: "#818CF8")     // For Dark Mode glows
     static let indigoDeep = Color(hex: "#4F46E5")       // For pressed states
    // MARK: - Background Colors
    
    // Light Mode Backgrounds
    static let lightBackground = iceWhite
    static let lightBackgroundSec = slateLight1
    static let lightBackgroundTer = slateLight2
    
    // Dark Mode Backgrounds
    static let darkBackground = midnight
    static let darkBackgroundSec = midnightElevated
    static let darkBackgroundTer = midnightAlt
    
    // MARK: - Accent Colors
    
    static let accent = Color.orange
    static let accentSecondary = Color(hex: "#FF9500")
 
    // MARK: - Text Colors
    
    // Dark Mode Text
 
    static let textTertiaryDark = textPrimaryDark.opacity(0.6) // #EBEBF599 equivalent
    static let textQuaternaryDark = textSecondaryDark.opacity(0.3) // #EBEBF54D equivalent
    
    // MARK: - Border Colors
    
    // Light Mode Borders
    static let primaryBorderLight = slateLight3
    static let secondaryBorderLight = slateLight4
    
    // Dark Mode Borders
    static let primaryBorderDark = textPrimaryDark
    static let secondaryBorderDark = textSecondaryDark
    
    // MARK: - Card Colors
    
    // Light Mode Cards
    static let primaryCardLight = white
    static let secondaryCardLight = slateLight1
    
    // Dark Mode Cards
    static let primaryCardDark = midnightElevated.opacity(0.4)
    static let secondaryCardDark = midnightAlt
    
    // MARK: - Shadow Colors
    
    // Light Mode Shadows
    static let primaryShadowLight = Color.black.opacity(0.15)
    static let secondaryShadowLight = Color.black.opacity(0.08)
    
    // Dark Mode Shadows
    static let primaryShadowDark = Color.black.opacity(0.4)
    static let secondaryShadowDark = Color.black.opacity(0.2)
    
    // MARK: - Button Colors
    
    // Primary Button - Light Mode
    static let buttonPrimaryLight =  indigoPrimary.opacity(0.6)
    static let buttonPrimaryTextLight = white
    
    // Primary Button - Dark Mode
    static let buttonPrimaryDark = indigoBright.opacity(0.3)
    static let buttonPrimarytextPrimaryDark = white
    
    // Secondary Button - Light Mode
    static let buttonSecondaryLight = slateLight1
    static let buttonSecondaryTextLight = indigoDeep
    
    // Secondary Button - Dark Mode
    static let buttonSecondaryDark = midnightAlt
    static let buttonSecondarytextPrimaryDark = indigoDeep
    
    // Tertiary Button - Light Mode
    static let buttonTertiaryLight = Color.clear
    static let buttonTertiaryTextLight = indigoDeep
    
    // Tertiary Button - Dark Mode
    static let buttonTertiaryDark = Color.clear
    static let buttonTertiarytextPrimaryDark = indigoDeep
    
    static let darkShadow = Color.darkBackground
    static let lightShadow = Color.lightBackground
    
    
    /// One accent in both modes (it used to turn purple in dark mode).
    static func accent(for scheme: ColorScheme) -> Color {
        Color.orange
    }
//    // MARK: - New Brand Colors
//        static let budgetDarkGreen = Color(hex: "#012D2D")  // Primary
//        static let budgetSage = Color(hex: "#C0C4B1")       // Secondary/Background
//        static let budgetAccentOrange = Color(hex: "#DC704F") // Accent/Alert
//        
//        // Update existing aliases to use these new colors
//        static let budgetPrimary = budgetDarkGreen
//        static let budgetSecondary = budgetSage
//        static let budgetAccent = budgetAccentOrange
}

// MARK: - LinearGradient Extensions

extension LinearGradient {
    // MARK: - Base Gradient Colors (Reusable)
    
    static let transparent = LinearGradient(
        colors: [Color.clear],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let darkBackPrimary = LinearGradient(
        colors: [Color.darkBackground,Color.darkBackgroundSec],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let lightBackPrimary = LinearGradient(
        colors: [Color.lightBackground,Color.lightBackgroundSec],// slateLight1Color],
        startPoint: .top,
        endPoint: .bottom
    )
        
    static let darkShadow = LinearGradient(
        colors: [Color.lightBackground.opacity(0.1),Color.lightBackgroundSec.opacity(0.3)],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let lightShadow = LinearGradient(
        colors: [Color.darkBackground.opacity(0.1),Color.darkBackgroundSec.opacity(0.3)],// slateLight1Color],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let darkBackSec = LinearGradient(
        colors: [Color.darkBackgroundSec,Color.darkBackgroundTer],// midnightAltColor],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let lightBackSec = LinearGradient(
        colors: [Color.lightShadow,Color.lightBackgroundTer],// slateLight2Color],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let darkBackTer = LinearGradient(
        colors: [Color.darkBackgroundTer, Color.lightBackground],// textPrimaryDarkColor],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let lightBackTer = LinearGradient(
        colors: [Color.lightBackgroundTer,Color.darkBackground],// slateLight4Color],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let greenToYellow = LinearGradient(
        colors: [Color.green, Color.yellow],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let subtleCard = LinearGradient(
        colors: [Color.secondaryCardLight ,Color.primaryShadowDark.opacity(0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let darkCard = LinearGradient(
        colors: [Color.secondaryCardLight,Color.primaryShadowLight.opacity(0.4)],// midnightAltColor],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentHighlight = LinearGradient(
        colors: [Color.orange, Color.pink],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    // Button Gradients - Light Mode
    static let buttonPrimaryGradientLight = LinearGradient(
        colors: [Color.primaryCardDark,Color.secondaryCardDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let buttonSecondaryGradientLight = LinearGradient(
        colors: [ Color.darkBackground.opacity(0.6), Color.primaryCardDark  ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Button Gradients – Dark Mode (Improved)
    static let buttonPrimaryGradientDark = LinearGradient(
        colors: [
            Color.buttonPrimaryDark.opacity(0.95),
            Color.buttonSecondaryDark.opacity(0.9)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    
    static let buttonSecondaryGradientDark = LinearGradient(
        colors: [Color.buttonPrimaryLight,
                 Color.buttonPrimaryDark],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static func backgroundPrimary(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? lightBackPrimary : darkBackPrimary
        }
    static func backgroundSecondary(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? lightBackSec : darkBackSec
        }
        
        static func backgroundTertiary(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? lightBackTer : darkBackTer
        }
        
        static func shadow(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? lightShadow : darkShadow
        }
        
        static func buttonPrimary(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? buttonPrimaryGradientLight : buttonPrimaryGradientDark
        }
        
        static func buttonSecondary(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? buttonSecondaryGradientLight : buttonSecondaryGradientDark
        }
        
        static func card(for scheme: ColorScheme) -> LinearGradient {
            scheme == .light ? subtleCard : darkCard
        }
        
}

// MARK: - Color Helper Functions

extension Color {
    // MARK: Background Colours
    static func backgroundTransparent(for scheme: ColorScheme) -> LinearGradient {
        LinearGradient.transparent
    }

    // Every screen draws from the same paper-and-ink theme (see `AppTheme`), so the
    // old gradient helpers now return flat theme colors.

    static func backgroundPrimary(for scheme: ColorScheme) -> LinearGradient {
        AppTheme.flat(AppTheme.paper(scheme))
    }

    static func backgroundSecondary(for scheme: ColorScheme) -> LinearGradient {
        AppTheme.flat(AppTheme.page(scheme))
    }

    static func transparent(for scheme: ColorScheme) -> LinearGradient {
        LinearGradient.transparent
    }

    static func backgroundTertiary(for scheme: ColorScheme) -> LinearGradient {
        AppTheme.flat(AppTheme.page(scheme))
    }

    static func backgroundTertiaryColor(for scheme: ColorScheme) -> Color {
        AppTheme.paper(scheme)
    }

    static func backgroundSecondaryColor(for scheme: ColorScheme) -> Color {
        AppTheme.page(scheme)
    }

    /// Depth comes from the page against the paper and a hairline, not shadows.
    static func shadow(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.black.opacity(0.04) : Color.clear
    }

    static func cardBackground(for scheme: ColorScheme) -> Color {
        AppTheme.page(scheme)
    }

    // MARK: Text Colours (warm ink: primary, secondary, tertiary)
    static func textPrimary(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color(hex: "#1F1B16") : Color(hex: "#F3EEE6")
    }

    static func textSecondary(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color(hex: "#6B6358") : Color(hex: "#B5AC9F")
    }

    static func textTertiary(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color(hex: "#9A9184") : Color(hex: "#847C70")
    }

    static func textQuaternary(for scheme: ColorScheme) -> Color {
        textTertiary(for: scheme).opacity(0.6)
    }

    // MARK: Selection Color
    static func isSelected(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? Color.white
            : Color.gray
    }

    // MARK: Border Colours
    static func border(for scheme: ColorScheme) -> Color {
        AppTheme.rule(scheme)
    }

    // MARK: Button Colours
    static func buttonPrimary(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.buttonPrimaryLight : Color.buttonPrimaryDark
    }
    
    static func buttonSecondary(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? Color.buttonSecondaryLight : Color.buttonSecondaryDark
    }
    
    static func buttonTertiary(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.buttonTertiaryLight : Color.buttonTertiaryDark
    }
    
    static func randomUIColor() -> Color {
            let uiColor = UIColor(
                red: CGFloat.random(in: 0...1),
                green: CGFloat.random(in: 0...1),
                blue: CGFloat.random(in: 0...1),
                alpha: 1.0
            )
            return Color(uiColor)
        }
    
    var hexToString: String {
        guard let components = UIColor(self).cgColor.components else {
            return "000000"
        }
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        return String(
            format: "%02lX%02lX%02lX",
            lroundf(r * 255),
            lroundf(g * 255),
            lroundf(b * 255)
        )
    }
    
    // MARK: - Color Scheme Aware Gradients
    
        
        static func shadow(for scheme: ColorScheme) -> LinearGradient {
            scheme == .dark ? LinearGradient.darkShadow : LinearGradient.lightShadow
        }
        
        static func buttonPrimaryGradient(for scheme: ColorScheme) -> LinearGradient {
            scheme == .dark ? LinearGradient.buttonPrimaryGradientDark : LinearGradient.buttonPrimaryGradientLight
        }
        
        static func buttonSecondaryGradient(for scheme: ColorScheme) -> LinearGradient {
            scheme == .dark ? LinearGradient.buttonSecondaryGradientDark : LinearGradient.buttonSecondaryGradientLight
        }
        
        static func card(for scheme: ColorScheme) -> LinearGradient {
            scheme == .dark ? LinearGradient.darkCard : LinearGradient.subtleCard
        }
        
        // MARK: - Convenience View Modifiers
        
        /// Applies the appropriate background gradient based on color scheme
        static func backgroundGradient(_ scheme: ColorScheme) -> LinearGradient {
            backgroundPrimary(for: scheme)
        }
        
        /// Applies the appropriate card gradient based on color scheme
        static func cardGradient(_ scheme: ColorScheme) -> LinearGradient {
            card(for: scheme)
        }
        
        /// Applies the appropriate button gradient based on color scheme and button type
        static func buttonGradient(_ scheme: ColorScheme, isPrimary: Bool = true) -> LinearGradient {
            isPrimary ? buttonPrimaryGradient(for: scheme) : buttonSecondaryGradient(for: scheme)
        }
    
}

// MARK: - Ink palette

/// The app's habit colors: a curated set of inks that look good together on paper,
/// each with a brighter variant for dark mode. Any stored hex (old picker colors,
/// templates, seeds) is shown as its nearest ink, so every habit stays in the set
/// without migrating data.
enum Ink: String, CaseIterable, Identifiable {
    case tomato, tangerine, marigold, moss, fern, teal, sky, indigo, violet, berry, rose, clay, slate

    var id: String { rawValue }
    var name: String { rawValue.capitalized }

    /// Canonical hex, saved on the habit.
    var hex: String { lightHex }

    var lightHex: String {
        switch self {
        case .tomato:    return "#E4573D"
        case .tangerine: return "#F08A24"
        case .marigold:  return "#E3A92A"
        case .moss:      return "#7FA83A"
        case .fern:      return "#2F9E6B"
        case .teal:      return "#1B9A98"
        case .sky:       return "#2E8FD6"
        case .indigo:    return "#5160D8"
        case .violet:    return "#8A5CD6"
        case .berry:     return "#BF4A92"
        case .rose:      return "#E5627C"
        case .clay:      return "#A86B49"
        case .slate:     return "#667789"
        }
    }

    var darkHex: String {
        switch self {
        case .tomato:    return "#FF7B62"
        case .tangerine: return "#FFA347"
        case .marigold:  return "#F5C54E"
        case .moss:      return "#9DC955"
        case .fern:      return "#4CC38A"
        case .teal:      return "#3FC1BF"
        case .sky:       return "#5AB0F0"
        case .indigo:    return "#7C89F0"
        case .violet:    return "#A985F0"
        case .berry:     return "#E070B4"
        case .rose:      return "#FF8DA0"
        case .clay:      return "#C98D69"
        case .slate:     return "#93A3B4"
        }
    }

    /// Adapts to light and dark mode.
    var color: Color {
        let light = Self.rgb(lightHex), dark = Self.rgb(darkHex)
        return Color(UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.r, green: c.g, blue: c.b, alpha: 1)
        })
    }

    private static var cache: [String: Ink] = [:]
    private static let cacheLock = NSLock()

    /// The ink closest in hue to any hex color.
    static func nearest(toHex hex: String) -> Ink {
        let key = hex.uppercased()
        cacheLock.lock(); defer { cacheLock.unlock() }
        if let cached = cache[key] { return cached }
        if let exact = allCases.first(where: { $0.lightHex == key || $0.darkHex == key }) {
            cache[key] = exact
            return exact
        }

        let target = hsb(rgb(hex))
        let result: Ink
        if target.s < 0.18 {
            result = .slate
        } else if target.h > 12, target.h < 40, target.b < 0.72 {
            result = .clay // browns
        } else {
            result = allCases
                .filter { $0 != .slate && $0 != .clay }
                .min { hueDistance(hsb(rgb($0.lightHex)).h, target.h) < hueDistance(hsb(rgb($1.lightHex)).h, target.h) }
                ?? .sky
        }
        cache[key] = result
        return result
    }

    private static func hueDistance(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }

    private static func rgb(_ hex: String) -> (r: Double, g: Double, b: Double) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&int)
        guard clean.count == 6 else { return (0.4, 0.47, 0.54) }
        return (Double(int >> 16) / 255, Double(int >> 8 & 0xFF) / 255, Double(int & 0xFF) / 255)
    }

    /// Hue in degrees, saturation and brightness in 0...1.
    private static func hsb(_ c: (r: Double, g: Double, b: Double)) -> (h: Double, s: Double, b: Double) {
        let maxV = max(c.r, c.g, c.b), minV = min(c.r, c.g, c.b), delta = maxV - minV
        var h = 0.0
        if delta > 0 {
            if maxV == c.r { h = 60 * ((c.g - c.b) / delta).truncatingRemainder(dividingBy: 6) }
            else if maxV == c.g { h = 60 * ((c.b - c.r) / delta + 2) }
            else { h = 60 * ((c.r - c.g) / delta + 4) }
        }
        if h < 0 { h += 360 }
        return (h, maxV == 0 ? 0 : delta / maxV, maxV)
    }
}

// MARK: - Mood colors

/// Mood on one warm-to-cool scale: bright days are sunlit, low days are rain-colored.
enum MoodInk {
    /// "Sunny", "Bright", "Cloudy", "Dusky", "Rainy"
    static func weatherName(forScore score: Double) -> String {
        switch score {
        case 4.5...: return "Sunny"
        case 3.5..<4.5: return "Bright"
        case 2.5..<3.5: return "Cloudy"
        case 1.5..<2.5: return "Dusky"
        default: return "Rainy"
        }
    }

    static func weatherSymbol(forScore score: Double) -> String {
        switch score {
        case 4.5...: return "sun.max.fill"
        case 3.5..<4.5: return "cloud.sun.fill"
        case 2.5..<3.5: return "cloud.fill"
        case 1.5..<2.5: return "cloud.moon.fill"
        default: return "cloud.rain.fill"
        }
    }

    static func color(forScore score: Double) -> Color {
        switch score {
        case 4.5...: return Color(light: "#F2B33D", dark: "#F7C65A") // sunshine
        case 3.5..<4.5: return Color(light: "#4FB37C", dark: "#63C994") // leaf
        case 2.5..<3.5: return Color(light: "#9AA6B2", dark: "#A9B5C1") // mist
        case 1.5..<2.5: return Color(light: "#7D86D8", dark: "#99A1EC") // dusk
        default: return Color(light: "#56688F", dark: "#7D90B8") // rain
        }
    }
}

extension Color {
    /// A color with separate light and dark mode values.
    init(light: String, dark: String) {
        let l = UIColor(Color(hex: light)), d = UIColor(Color(hex: dark))
        self.init(UIColor { $0.userInterfaceStyle == .dark ? d : l })
    }
}

// MARK: - Theme

/// The app-wide surfaces: warm paper behind everything, a lighter page for cards and
/// lists, and a hairline rule. `JournalPalette` and the older `Color` helpers both read from here.
enum AppTheme {
    /// The paper behind every screen. Once today's mood is logged it leans very slightly
    /// toward the mood's color (warmer on sunny days, cooler on rainy ones).
    static func paper(_ scheme: ColorScheme) -> Color {
        let base = scheme == .dark ? Color(hex: "#161412") : Color(hex: "#F8F3EA")
        guard let tint = MoodAtmosphere.shared.weather?.color else { return base }
        return base.mix(with: tint, by: scheme == .dark ? 0.07 : 0.08)
    }

    static func page(_ scheme: ColorScheme) -> Color {
        let base = scheme == .dark ? Color(hex: "#221F1B") : Color(hex: "#FFFDF8")
        guard let tint = MoodAtmosphere.shared.weather?.color else { return base }
        return base.mix(with: tint, by: 0.025)
    }

    static func rule(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.12) : Color(hex: "#3B352C").opacity(0.12)
    }

    static func flat(_ color: Color) -> LinearGradient {
        LinearGradient(colors: [color], startPoint: .top, endPoint: .bottom)
    }
}

// MARK: - Mood weather

/// A mood as weather: the app's way of showing how a day feels.
enum MoodWeather: String, CaseIterable {
    case sunny, bright, cloudy, dusky, rainy

    init(score: Double) {
        switch score {
        case 4.5...: self = .sunny
        case 3.5..<4.5: self = .bright
        case 2.5..<3.5: self = .cloudy
        case 1.5..<2.5: self = .dusky
        default: self = .rainy
        }
    }

    private var score: Double {
        switch self {
        case .sunny: 5
        case .bright: 4
        case .cloudy: 3
        case .dusky: 2
        case .rainy: 1
        }
    }

    var name: String { MoodInk.weatherName(forScore: score) }
    var symbol: String { MoodInk.weatherSymbol(forScore: score) }
    var color: Color { MoodInk.color(forScore: score) }

    /// Heavier days: Home puts the easiest habits first.
    var isLow: Bool { self == .dusky || self == .rainy }

    /// A short line for the day, picked by date so it stays the same all day.
    func message(for date: Date) -> String {
        let lines: [String]
        switch self {
        case .sunny:
            lines = ["A bright one. Ride the momentum.",
                     "Sunny inside. A good day to stretch a goal.",
                     "Feeling great. Pass a little of it on."]
        case .bright:
            lines = ["A good day. Keep it steady.",
                     "Clear skies. One habit at a time.",
                     "Good energy. Spend some on something hard."]
        case .cloudy:
            lines = ["An ordinary day. Ordinary is fine.",
                     "Steady as it goes.",
                     "A quiet day. Small steps still count."]
        case .dusky:
            lines = ["A heavier day. Be gentle with yourself.",
                     "Low battery. Start with the easiest habit.",
                     "Rest is a habit too."]
        case .rainy:
            lines = ["Go easy today. One small habit counts.",
                     "Rough weather. Do the smallest thing first.",
                     "It's okay to have a hard day."]
        }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        return lines[day % lines.count]
    }
}

/// Today's mood weather, shared app-wide. Reading it inside a view body makes that view
/// update when the mood is logged, which is how the paper tint reaches every screen.
@Observable
nonisolated final class MoodAtmosphere: @unchecked Sendable {
    static let shared = MoodAtmosphere()
    var weather: MoodWeather?
    private init() {}
}
