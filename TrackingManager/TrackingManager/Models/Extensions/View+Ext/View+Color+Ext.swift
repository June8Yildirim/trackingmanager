//
//  View+Color+Ext.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-27.
//
import SwiftUI

extension View {

    func darkShadowPressed1() -> some View {
        self.shadow(color: Color.antiFlashWhite.opacity(0.2), radius: 10, x: 5, y: 5)
    }
    func darkShadowPressed2() -> some View {
        self.shadow(color: Color.darkGreen.opacity(0.7), radius: 10, x: -5, y: -5)
    }
    
    func darkShadowMain1() -> some View {
        self.shadow(color: Color.antiFlashWhite.opacity(0.4), radius: 5, x: -5, y: -5)
    }
    func darkShadowMain2() -> some View {
        self.shadow(color: Color.darkGreen.opacity(0.5), radius: 5, x: 5, y: 5)
    }
    
    func darkStartShadow() -> some View {
        self.shadow(color: Color.forest, radius: 5, x: -10, y: -10)
    }
    func darkEndShadow() -> some View {
        self.shadow(color: Color.frog, radius: 5, x: 10, y: 10)
    }
    func lightStartShadow() -> some View {
        self.shadow(color: Color.pistachio, radius: 4, x: -5, y: -5)
    }
    func lightEndShadow() -> some View {
        self.shadow(color: Color.antiFlashWhite, radius: 4, x: 5, y: 5)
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
