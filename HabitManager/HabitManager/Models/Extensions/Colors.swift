//
//  Colors.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
 

import Foundation
import SwiftUI

extension Color {
    // MARK: Background Colours
    static func backgroundTransparent(for scheme: ColorScheme) -> LinearGradient {
        LinearGradient(
              colors: [Color.clear],
              startPoint: .top,
              endPoint: .bottom
          )
    }
    
 static func backgroundPrimary(for scheme: ColorScheme) -> LinearGradient {
        scheme == .light
            ? Color.lightBackground : Color.darkBackground
    }

    static func backgroundSecondary(for scheme: ColorScheme)
        -> LinearGradient
    {
        scheme == .light
            ? Color.lightBackgroundSec : Color.darkBackgroundSec
    }

    static func backgroundTertiary(for scheme: ColorScheme)
        -> LinearGradient
    {
        scheme == .light
            ? Color.lightBackgroundTer : Color.darkBackgroundTer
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
            ? Color.textTertiaryLight
            : Color.textTertiaryDark
    }
    static func textQuaternary(for scheme: ColorScheme) -> Color {
        scheme == .light
            ? Color.textQuaternaryLight
            : Color.textQuaternaryDark
    }

    // MARK: Text Colours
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
}
