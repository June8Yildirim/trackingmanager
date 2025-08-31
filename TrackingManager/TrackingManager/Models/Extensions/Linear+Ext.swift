//
//
//  Color+Ext.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-08.
//

import Foundation
import SwiftUI

extension LinearGradient {
    init(_ colors: Color...) {
        self.init(
            gradient: Gradient(colors: colors),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

}
extension LinearGradient {

    // Deep Forest Gradient
    static let darkBackPrimary = LinearGradient(
        colors: [.richBlack, .basil, .bangledeshGreen],
        startPoint: .bottom,
        endPoint: .top
    )
    // Mint Fresh Gradient
    static let lightBackPrimary = LinearGradient(
        colors: [.antiFlashWhite, .pistachio],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    // Premium Green Gradient
    static let darkBackSec = LinearGradient(
        colors: [Color.bangledeshGreen, Color.basil],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    // Premium Green Gradient
    static let darkBackTer = LinearGradient(
        colors: [.basil, .forest, .frog, .mint],
        startPoint: .top,
        endPoint: .bottom
    )
    // Premium Green Gradient
    static let lightBackSec = LinearGradient(
        colors: [.caribbeanGreen, .mountainMeadow, .mint],
        startPoint: .leading,
        endPoint: .trailing
    )
    // Premium Green Gradient
    static let lightBackTer = LinearGradient(
        colors: [Color(hex: "#93fd70"), Color(hex: "#30786f")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Premium Green Gradient
    static let gradLightTer = LinearGradient(
        colors: [Color(hex: "#CCFFAA"), Color(hex: "#1e5853")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Emerald Journey Gradient
    static let emeraldJourney = LinearGradient(
        colors: [.basil, .forest, .frog, .mint],
        startPoint: .top,
        endPoint: .bottom
    )
    // Deep Forest Gradient
    static let cardGradientBackground = LinearGradient(
        colors: [.mountainMeadow, .caribbeanGreen],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Caribbean Waves Gradient
    static let caribbeanWaves = LinearGradient(
        colors: [.caribbeanGreen, .mountainMeadow, .mint],
        startPoint: .leading,
        endPoint: .trailing
    )

    // Dark to Light Gradient
    static let natureTransition = LinearGradient(
        colors: [.richBlack, .pine, .forest, .mountainMeadow, .antiFlashWhite],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Premium Green Gradient
    static let premiumGreen = LinearGradient(
        colors: [.bangledeshGreen, .frog, .caribbeanGreen],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    // Premium Green Gradient

}

extension LinearGradient {
    // Yellow to Cream - #E3EF28 to #FFFDFF
    static let yellowToCream = LinearGradient(
        stops: [
            .init(
                color: Color(red: 227 / 255, green: 239 / 255, blue: 40 / 255),
                location: 0.0
            ),
            .init(
                color: Color(red: 255 / 255, green: 253 / 255, blue: 238 / 255),
                location: 0.88
            ),
        ],
        startPoint: .bottom,
        endPoint: .top
    )

    // Green to Yellow - #076653 to #E3EF26 to #E2FBCE
    static let greenToYellow = LinearGradient(
        stops: [
            .init(
                color: Color(red: 7 / 255, green: 102 / 255, blue: 83 / 255),
                location: 0.0
            ),
            .init(
                color: Color(red: 227 / 255, green: 239 / 255, blue: 38 / 255),
                location: 0.7
            ),
            .init(
                color: Color(red: 226 / 255, green: 251 / 255, blue: 206 / 255),
                location: 1.0
            ),
        ],
        startPoint: .bottom,
        endPoint: .top
    )

}

extension LinearGradient {
    // Green to Yellow - Smoother transition with more color stops
    static let greenToYellowSmooth = LinearGradient(
        stops: [
            .init(
                color: Color(red: 7 / 255, green: 102 / 255, blue: 83 / 255),
                location: 0.0
            ),  // #076653
            .init(
                color: Color(red: 9 / 255, green: 115 / 255, blue: 92 / 255),
                location: 0.2
            ),  // Intermediate
            .init(
                color: Color(red: 45 / 255, green: 150 / 255, blue: 110 / 255),
                location: 0.4
            ),  // Intermediate
            .init(
                color: Color(red: 120 / 255, green: 190 / 255, blue: 100 / 255),
                location: 0.6
            ),  // Intermediate
            .init(
                color: Color(red: 180 / 255, green: 215 / 255, blue: 70 / 255),
                location: 0.8
            ),  // Intermediate
            .init(
                color: Color(red: 226 / 255, green: 251 / 255, blue: 206 / 255),
                location: 1.0
            ),  // #E2FBCE
        ],
        startPoint: .bottom,
        endPoint: .top
    )

    // Alternative: Green to Yellow with softer yellow
    static let greenToSoftYellow = LinearGradient(
        stops: [
            .init(
                color: Color(red: 7 / 255, green: 102 / 255, blue: 83 / 255),
                location: 0.0
            ),  // #076653
            .init(
                color: Color(red: 40 / 255, green: 130 / 255, blue: 100 / 255),
                location: 0.4
            ),  // Intermediate
            .init(
                color: Color(red: 150 / 255, green: 200 / 255, blue: 120 / 255),
                location: 0.7
            ),  // Softer green-yellow
            .init(
                color: Color(red: 210 / 255, green: 230 / 255, blue: 180 / 255),
                location: 0.9
            ),  // Softer yellow
            .init(
                color: Color(red: 240 / 255, green: 245 / 255, blue: 230 / 255),
                location: 1.0
            ),  // Very light cream
        ],
        startPoint: .bottom,
        endPoint: .top
    )

    // Dark Green to Yellow - Smoother transition
    static let darkGreenToYellowSmooth = LinearGradient(
        stops: [
            .init(
                color: Color(red: 12 / 255, green: 52 / 255, blue: 44 / 255),
                location: 0.0
            ),  // #0C342C
            .init(
                color: Color(red: 10 / 255, green: 70 / 255, blue: 58 / 255),
                location: 0.25
            ),  // Intermediate
            .init(
                color: Color(red: 8 / 255, green: 90 / 255, blue: 72 / 255),
                location: 0.5
            ),  // Intermediate
            .init(
                color: Color(red: 80 / 255, green: 150 / 255, blue: 90 / 255),
                location: 0.75
            ),  // Green-yellow mix
            .init(
                color: Color(red: 200 / 255, green: 220 / 255, blue: 120 / 255),
                location: 0.9
            ),  // Soft yellow
            .init(
                color: Color(red: 227 / 255, green: 239 / 255, blue: 38 / 255),
                location: 1.0
            ),  // #E3EF26
        ],
        startPoint: .bottom,
        endPoint: .top
    )

    // Softer Dark Green to Yellow
    static let darkGreenToSoftYellow = LinearGradient(
        stops: [
            .init(
                color: Color(red: 12 / 255, green: 52 / 255, blue: 44 / 255),
                location: 0.0
            ),  // #0C342C
            .init(
                color: Color(red: 15 / 255, green: 75 / 255, blue: 62 / 255),
                location: 0.3
            ),  // Intermediate
            .init(
                color: Color(red: 30 / 255, green: 110 / 255, blue: 85 / 255),
                location: 0.6
            ),  // Intermediate
            .init(
                color: Color(red: 120 / 255, green: 180 / 255, blue: 100 / 255),
                location: 0.8
            ),  // Softer transition
            .init(
                color: Color(red: 200 / 255, green: 230 / 255, blue: 150 / 255),
                location: 0.95
            ),  // Very soft yellow
            .init(
                color: Color(red: 227 / 255, green: 239 / 255, blue: 180 / 255),
                location: 1.0
            ),  // Lightened final yellow
        ],
        startPoint: .bottom,
        endPoint: .top
    )
}

extension LinearGradient {
    // MARK: - 130deg Gradients
    static let green130deg = LinearGradient(
        colors: [
            Color(red: 204 / 255, green: 255 / 255, blue: 170 / 255),
            Color(red: 30 / 255, green: 91 / 255, blue: 83 / 255),
        ],
        startPoint: UnitPoint(x: 0.0, y: 1.0),
        endPoint: UnitPoint(x: 0.766, y: 0.0)
    )

    // MARK: - 301deg Gradients
    static let green301deg = LinearGradient(
        colors: [
            Color(red: 147 / 255, green: 253 / 255, blue: 112 / 255),
            Color(red: 48 / 255, green: 120 / 255, blue: 111 / 255),
        ],
        startPoint: UnitPoint(x: 0.0, y: 0.0),
        endPoint: UnitPoint(x: 0.857, y: 0.857)
    )

    // MARK: - 128deg Gradients
    static let green128deg = LinearGradient(
        colors: [
            Color(red: 204 / 255, green: 255 / 255, blue: 170 / 255),
            Color(red: 30 / 255, green: 91 / 255, blue: 83 / 255),
        ],
        startPoint: UnitPoint(x: 0.0, y: 1.0),
        endPoint: UnitPoint(x: 0.788, y: 0.0)
    )

    // MARK: - Simplified versions (easier to use)
    static let freshMintToTeal = LinearGradient(
        colors: [Color(hex: "#ccffaa"), Color(hex: "#1e5b53")],
        startPoint: .bottomLeading,
        endPoint: .topTrailing
    )
 
}
