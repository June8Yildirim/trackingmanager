//
//  DarkRectButtonStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//


import SwiftUI



struct RectButtonStyle: ButtonStyle {
    var padding: CGFloat = 13
    var pressed: Bool?
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .padding(padding)
            .contentShape(RoundedRectangle(cornerRadius: 14))
            .background(
                ShapeBaseButtonBackgroundView(
                    isHighlighted: configuration.isPressed,
                    isPressed: pressed ?? false,
                    shape: RoundedRectangle(cornerRadius: 14)
                )
            )

    }
}


struct EllipseButtonStyle: ButtonStyle {
    var padding: CGFloat = 13
    var pressed: Bool?
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .padding(padding)
            .contentShape(RoundedRectangle(cornerRadius: 50))
            .background(
                ShapeBaseButtonBackgroundView(
                    isHighlighted: configuration.isPressed,
                    isPressed: pressed ?? false,
                    shape: RoundedRectangle(cornerRadius: 50)
                )
            )

    }
}
