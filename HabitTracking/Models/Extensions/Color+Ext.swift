//
//  Color_Ext.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftUI

extension Color {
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
    
    
    static func accent(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.orange : Color.purple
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

    static func backgroundPrimary(for scheme: ColorScheme) -> LinearGradient {
        scheme == .light
            ? LinearGradient.lightBackPrimary : LinearGradient.darkBackPrimary
    }

    static func backgroundSecondary(for scheme: ColorScheme) -> LinearGradient {
        scheme == .light
            ? LinearGradient.lightBackSec : LinearGradient.darkBackSec
    }
    
    static func transparent(for scheme: ColorScheme) -> LinearGradient {
        LinearGradient.transparent
    }

    static func backgroundTertiary(for scheme: ColorScheme) -> LinearGradient {
        scheme == .light
            ? LinearGradient.lightBackTer : LinearGradient.darkBackTer
    }
    
    static func backgroundTertiaryColor(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.lightBackgroundTer : Color.darkBackgroundTer
    }
    
    static func backgroundSecondaryColor(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.lightBackgroundSec : Color.darkBackgroundSec
    }

    static func shadow(for scheme: ColorScheme) ->Color {
        scheme == .light
        ? Color.lightShadow : Color.darkShadow
    }
    
    static func cardBackground(for scheme: ColorScheme) -> Color {
        scheme == .light ? primaryCardLight : primaryCardDark
    }
    
    // MARK: Text Colours
    static func textPrimary(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.textPrimaryLight : Color.textPrimaryDark
    }
    
    static func textSecondary(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? .textSecondaryLight
            : .textSecondaryDark
    }
    
    static func textTertiary(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? Color.textQuaternaryDark
            : Color.textTertiaryDark
    }
    
    static func textQuaternary(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? Color.textTertiaryDark
            : Color.textQuaternaryDark
    }

    // MARK: Selection Color
    static func isSelected(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? Color.white
            : Color.gray
    }

    // MARK: Border Colours
    static func border(for scheme: ColorScheme) -> Color {
        scheme == .light ? Color.primaryBorderLight : Color.primaryBorderDark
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
