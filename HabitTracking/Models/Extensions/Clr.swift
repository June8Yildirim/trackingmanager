////
////  Clr.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
////
////  Color_Ext.swift
////  HabitTracking
////
////  Created by Cuneyt Yildirim on 2025-12-31.
////
//
//import Foundation
//import SwiftUI
//
//extension Color {
//    init(hex: String) {
//        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
//        var int: UInt64 = 0
//        Scanner(string: hex).scanHexInt64(&int)
//        let a, r, g, b: UInt64
//        switch hex.count {
//        case 3: // RGB (12-bit)
//            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
//        case 6: // RGB (24-bit)
//            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
//        case 8: // ARGB (32-bit)
//            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
//        default:
//            (a, r, g, b) = (255, 0, 0, 0)
//        }
//        self.init(
//            .sRGB,
//            red: Double(r) / 255,
//            green: Double(g) / 255,
//            blue:  Double(b) / 255,
//            opacity: Double(a) / 255
//        )
//    }
//}
//    
//   extension Color {
// 
//      
//       
//       static let transparent = LinearGradient.transparent
//       
//
//       static let darkBackground = LinearGradient.darkBackPrimary
//       static let lightBackground = LinearGradient.lightBackPrimary
//     
//       static let darkBackgroundSec = LinearGradient.darkBackSec
//       static let lightBackgroundSec = LinearGradient.lightBackSec
//       static let darkBackgroundTer = LinearGradient.darkBackTer
//       static let lightBackgroundTer = LinearGradient.lightBackTer
//       
//     
//       // Accent / brand colors
//       static let accent = Color.orange
//       static let accentGradient = LinearGradient.
//    
//       static let yellow = Color(red: 0.965, green: 0.984, blue: 0.478)
//       static let orange = Color(red: 1.0, green: 0.561, blue: 0.0)
//       static let greenYellow = Color(red: 0.714, green: 0.961, blue: 0.0)
//       static let yellowGreen = Color(red: 0.0, green: 1.0, blue: 0.612)
//       static let cyan = Color(red: 0.0, green: 1.0, blue: 0.871)
//       static let green = Color(red: 0.031, green: 0.796, blue: 0.0)
//       static let teal = Color(red: 0.071, green: 0.6, blue: 0.565)
//       static let pink = Color(red: 1.0, green: 0.176, blue: 0.820)
//       static let purple = Color(red: 0.6, green: 0.161, blue: 0.918)
//
//       static let textPrimaryLight =
//       static let textPrimaryDark =
//       static let textSecondaryLight =
//       static let textSecondaryDark =
//       static let textTertiaryLight =
//       static let textTertiaryDark =
//       static let textQuaternaryLight =
//       static let textQuaternaryDark =
//
//       // Border Colors
//       static let primaryBorderLight =
//       static let primaryBorderDark =
//
//       static let secondaryBorderLight =
//       static let secondaryBorderDark =
//
//       // Card Colors
//       static let primaryCardLight =
//       static let primaryCardDark =
//
//       static let secondaryCardLight =
//       static let secondaryCardDark =
//
//       // Shadow Colors
//       static let primaryShadowLight =
//       static let primaryShadowDark =
//       static let secondaryShadowLight =
//       static let secondaryShadowDark =
//
//       static let subtleCard = LinearGradient(
//           colors: [, , .],
//           startPoint: .topLeading,
//           endPoint: .bottomTrailing
//       )
//
//       static let darkCard = LinearGradient(
//           colors: [., .],
//           startPoint: .topLeading,
//           endPoint: .bottomTrailing
//       )
//
//       static let accentHighlight = LinearGradient(
//           colors: [., .],
//           startPoint: .leading,
//           endPoint: .trailing
//       )
//       // Button Colors
//       // Primary Button - Main action buttons (Sign Up, Purchase, etc.)
//       static let buttonPrimaryLight =
//       static let buttonPrimaryDark =
//       static let buttonPrimaryTextLight =
//       static let buttonPrimaryTextDark =
//
//       // Secondary Button - Alternative actions (Cancel, Back, etc.)
//       static let buttonSecondaryLight =
//       static let buttonSecondaryDark =
//       static let buttonSecondaryTextLight =
//       static let buttonSecondaryTextDark =
//       // Tertiary Button - Subtle actions (Links, minimal emphasis)
//       static let buttonTertiaryLight = Color.clear // Transparent background
//       static let buttonTertiaryDark = Color.clear // Transparent background
//       static let buttonTertiaryTextLight =
//       static let buttonTertiaryTextDark =
//
//       // Button Gradients (Optional premium styling)
//       static let buttonPrimaryGradientLight = LinearGradient(
//           colors: [., .],
//           startPoint: .leading,
//           endPoint: .trailing
//       )
//
//       static let buttonPrimaryGradientDark = LinearGradient(
//           colors: [., .],
//           startPoint: .leading,
//           endPoint: .trailing
//       )
//
//       static let buttonSecondaryGradientLight = LinearGradient(
//           colors: [., .],
//           startPoint: .leading,
//           endPoint: .trailing
//       )
//
//       static let buttonSecondaryGradientDark = LinearGradient(
//           colors: [., .],
//           startPoint: .leading,
//           endPoint: .trailing
//       )
//      
//    
//      
//   }
//
//    // MARK: Background Colours
//    static func backgroundTransparent(for scheme: ColorScheme) -> LinearGradient
//    {
//        LinearGradient(
//            colors: [Color.clear],
//            startPoint: .top,
//            endPoint: .bottom
//        )
//    }
//
//    static func backgroundPrimary(for scheme: ColorScheme) -> LinearGradient {
//        scheme == .light
//            ? Color.lightBackground : Color.darkBackground
//    }
//
//    static func backgroundSecondary(for scheme: ColorScheme)
//        -> LinearGradient
//    {
//        scheme == .light
//            ? Color.lightBackgroundSec : Color.darkBackgroundSec
//    }
//    static func transparent(for scheme: ColorScheme)
//        -> LinearGradient
//    {
//        scheme == .light
//            ? Color.transparent : Color.transparent
//    }
//
//    static func backgroundTertiary(for scheme: ColorScheme)
//        -> LinearGradient
//    {
//        scheme == .light
//            ? Color.lightBackgroundTer : Color.darkBackgroundTer
//    }
//
//    // MARK: Text Colours
//    static func textPrimary(for scheme: ColorScheme) -> Color {
//        scheme == .light ? Color.textPrimaryLight : Color.textPrimaryDark
//    }
//    static func textSecondary(for scheme: ColorScheme) -> Color {
//        scheme == .light
//            ? .textSecondaryLight
//            : .textSecondaryDark
//    }
//    static func textTertiary(for scheme: ColorScheme) -> Color {
//        scheme == .light
//            ? Color.textTertiaryLight
//            : Color.textTertiaryDark
//    }
//    static func textQuaternary(for scheme: ColorScheme) -> Color {
//        scheme == .light
//            ? Color.textQuaternaryLight
//            : Color.textQuaternaryDark
//    }
//
//    // MARK: Text Colours
//    static func isSelected(for scheme: ColorScheme) -> Color {
//        scheme == .light
//            ? Color.white
//            : Color.gray
//    }
//
//    // MARK: Border Colours
//    static func border(for scheme: ColorScheme) -> Color {
//        scheme == .light ? Color.primaryBorderLight : Color.primaryBorderDark
//    }
//
//    // MARK: Button Colours
//    static func buttonPrimary(for scheme: ColorScheme) -> Color {
//        scheme == .light ? Color.buttonPrimaryLight : Color.buttonPrimaryDark
//    }
//    static func buttonSecondary(for scheme: ColorScheme) -> Color {
//        scheme == .light
//            ? Color.buttonSecondaryLight : Color.buttonSecondaryDark
//    }
//    static func buttonTertiary(for scheme: ColorScheme) -> Color {
//        scheme == .light ? Color.buttonTertiaryLight : Color.buttonTertiaryDark
//    }
//}
