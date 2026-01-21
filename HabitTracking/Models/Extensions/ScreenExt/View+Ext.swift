//
//  View+Ext.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

extension View {

    func darkShadowPressed1() -> some View {
        self.shadow(color: Color.white.opacity(0.2), radius: 10, x: 5, y: 5)
    }
    func darkShadowPressed2() -> some View {
        self.shadow(color: Color.primaryShadowDark.opacity(0.7), radius: 10, x: -5, y: -5)
    }
    
    func darkShadowMain1() -> some View {
        self.shadow(color: Color.white.opacity(0.4), radius: 5, x: -5, y: -5)
    }
    func darkShadowMain2() -> some View {
        self.shadow(color: Color.primaryShadowDark.opacity(0.5), radius: 5, x: 5, y: 5)
    }
    
    func darkStartShadow() -> some View {
        self.shadow(color: Color.green.opacity(0.3), radius: 5, x: -10, y: -10)
    }
    func darkEndShadow() -> some View {
        self.shadow(color: Color.teal.opacity(0.3), radius: 5, x: 10, y: 10)
    }
    func lightStartShadow() -> some View {
        self.shadow(color: Color.yellowGreen.opacity(0.3), radius: 4, x: -5, y: -5)
    }
    func lightEndShadow() -> some View {
        self.shadow(color: Color.white.opacity(0.5), radius: 4, x: 5, y: 5)
    }


    // Complete adaptive shadow that applies both start and end shadows
    func adaptiveShadowEnd(for scheme: ColorScheme) -> some View {
        Group {
            if scheme == .dark {
                self.darkEndShadow()
            } else {
                self.lightEndShadow()
            }
        }
    }

    // Complete adaptive shadow that applies both start and end shadows
    func adaptiveShadowStart(for scheme: ColorScheme) -> some View {
        Group {
            if scheme == .dark {
                self.darkStartShadow()
            } else {
                self.lightStartShadow()
            }
        }
    }

}
//extension View {
//    func appFont(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> some View {
//        self.font(.custom("American Typewriter", size: UIFont.preferredFont(forTextStyle: UIFont.TextStyle(from: style)).pointSize, relativeTo: style))
//            .fontWeight(weight)
//    }
//}

// Map SwiftUI TextStyle to UIFont for dynamic sizing
//extension UIFont.TextStyle {
//    init(from style: Font.TextStyle) {
//        switch style {
//        case .largeTitle: self = .largeTitle
//        case .title: self = .title1
//        case .headline: self = .headline
//        case .body: self = .body
//        case .caption: self = .caption1
//        default: self = .body
//        }
//    }
//}
