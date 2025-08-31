//
//  LightRectButtonStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//
import SwiftUI

struct LightRectButtonStyle: ButtonStyle {
    var padding: CGFloat = 20
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .padding(padding)
            .contentShape(RoundedRectangle(cornerRadius: 14))
            .background(
                LightBackground(
                    isHighlighted: configuration.isPressed,
                    shape: RoundedRectangle(cornerRadius: 14)
                )
            )

    }
}
