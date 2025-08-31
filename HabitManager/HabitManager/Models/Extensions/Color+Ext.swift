//
//  Color+Ext.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import Foundation
import SwiftUI
 
 
extension Color {

    static let richBlack = Color(hex: "#031B1A")
    static let darkGreen = Color(hex: "#052223")
    static let bangledeshGreen = Color(
        hex: "#06624A"
    )
    static let mountainMeadow = Color(
        hex: "#2CC394"
    )
    static let caribbeanGreen = Color(
        hex: "##14DF82"
    )
    static let antiFlashWhite = Color(
        hex: "#F1F7F6"
    )
    static let pine = Color(
        hex: "#07302D"
    )
    static let basil = Color(
        hex: "#0B4438"
    )
    static let forest = Color(
        hex: "#095443"
    )
    static let frog = Color(
        hex: "#16876C"
    )
    static let mint = Color(
        hex: "#2EA88A"
    )
    static let stone = Color(
        hex: "#707E7C"
    )
    static let pistachio = Color(
        hex: "#ABCAC4"
    )
   

    static let darkBackground = LinearGradient.darkBackPrimary
    static let lightBackground = LinearGradient.lightBackPrimary
  
    static let darkBackgroundSec = LinearGradient.darkBackSec
    static let lightBackgroundSec = LinearGradient.lightBackSec
    
    static let darkBackgroundTer = LinearGradient.darkBackTer
    static let lightBackgroundTer = LinearGradient.lightBackTer
    
    static let natureTransition = LinearGradient.natureTransition
    static let greenToYellowSmooth = LinearGradient.greenToYellowSmooth

    // Accent / brand colors
    static let accent = Color.orange
    static let accentGradient = LinearGradient.greenToYellow
 
    static let yellow = Color(red: 0.965, green: 0.984, blue: 0.478)
    static let orange = Color(red: 1.0, green: 0.561, blue: 0.0)
    static let greenYellow = Color(red: 0.714, green: 0.961, blue: 0.0)
    static let yellowGreen = Color(red: 0.0, green: 1.0, blue: 0.612)
    static let cyan = Color(red: 0.0, green: 1.0, blue: 0.871)
    static let green = Color(red: 0.031, green: 0.796, blue: 0.0)
    static let teal = Color(red: 0.071, green: 0.6, blue: 0.565)
    static let pink = Color(red: 1.0, green: 0.176, blue: 0.820)
    static let purple = Color(red: 0.6, green: 0.161, blue: 0.918)

    static let textPrimaryLight = pine // Dark green for high contrast on light
    static let textPrimaryDark = antiFlashWhite // Off-white for dark backgrounds
    static let textSecondaryLight = basil // Slightly lighter than primary
    static let textSecondaryDark = pistachio // Soft green-tinted white
    static let textTertiaryLight = forest // Medium green for less emphasis
    static let textTertiaryDark = mint // Bright green accent for dark mode
    static let textQuaternaryLight = stone // Muted for subtle text
    static let textQuaternaryDark = stone // Same stone works for both modes

    // Border Colors
    static let primaryBorderLight = darkGreen // Strong definition on light
    static let primaryBorderDark = caribbeanGreen // Visible but not harsh on dark

    static let secondaryBorderLight = pistachio // Subtle borders on light
    static let secondaryBorderDark = basil // Subtle borders on dark

    // Card Colors
    static let primaryCardLight = antiFlashWhite // Clean white base
    static let primaryCardDark = pine // Deep dark green

    static let secondaryCardLight = pistachio // Tinted light card
    static let secondaryCardDark = basil // Medium dark card

    // Shadow Colors
    static let primaryShadowLight =  richBlack
    static let primaryShadowDark = frog
    static let secondaryShadowLight = forest
    static let secondaryShadowDark =  stone.opacity(0.4)

    static let subtleCard = LinearGradient(
        colors: [.antiFlashWhite, .pistachio, .mint],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let darkCard = LinearGradient(
        colors: [.pine, .basil],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentHighlight = LinearGradient(
        colors: [.frog, .mountainMeadow],
        startPoint: .leading,
        endPoint: .trailing
    )
    // Button Colors
    // Primary Button - Main action buttons (Sign Up, Purchase, etc.)
    static let buttonPrimaryLight = forest // Strong green for visibility
    static let buttonPrimaryDark = mountainMeadow // Bright accent for dark mode
    static let buttonPrimaryTextLight = antiFlashWhite // White text on dark button
    static let buttonPrimaryTextDark = pine // Dark text on bright button

    // Secondary Button - Alternative actions (Cancel, Back, etc.)
    static let buttonSecondaryLight = pistachio // Soft green background
    static let buttonSecondaryDark = basil // Medium dark background
    static let buttonSecondaryTextLight = forest // Dark green text
    static let buttonSecondaryTextDark = antiFlashWhite // Light text

    // Tertiary Button - Subtle actions (Links, minimal emphasis)
    static let buttonTertiaryLight = Color.clear // Transparent background
    static let buttonTertiaryDark = Color.clear // Transparent background
    static let buttonTertiaryTextLight = frog // Colored text only
    static let buttonTertiaryTextDark = mint // Bright accent text

    // Button Gradients (Optional premium styling)
    static let buttonPrimaryGradientLight = LinearGradient(
        colors: [.forest, .frog],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let buttonPrimaryGradientDark = LinearGradient(
        colors: [.mountainMeadow, .caribbeanGreen],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let buttonSecondaryGradientLight = LinearGradient(
        colors: [.pistachio, .mint],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let buttonSecondaryGradientDark = LinearGradient(
        colors: [.basil, .forest],
        startPoint: .leading,
        endPoint: .trailing
    )
   
 
   
}

 
 
// Extension to convert hex to Color
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a: UInt64
        let r: UInt64
        let g: UInt64
        let b: UInt64
        switch hex.count {
        case 3:  // RGB (12-bit)
            (a, r, g, b) = (
                255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17
            )
        case 6:  // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  // ARGB (32-bit)
            (a, r, g, b) = (
                int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF
            )
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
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
}
 
 
