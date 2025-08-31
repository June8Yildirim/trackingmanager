//
//  DarkBackgroundButton.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//

import SwiftUI

struct ShapeBaseButtonBackgroundView<S: Shape>: View {
    @Environment(\.colorScheme) private var colorScheme
    var isHighlighted: Bool
    var isPressed: Bool
    var shape: S

    var body: some View {
        ZStack {
            if isHighlighted {
                shape
                    .fill(Color.backgroundPrimary(for: colorScheme))
                    .overlay(
                        shape.lightStroke1()
                    )
                    .overlay(
                        shape.lightStroke2()
                    )

            } else {
                if isPressed {
                    shape
                        .fill(Color.backgroundPrimary(for: colorScheme))
                        .overlay(shape.darkStroke())
                } else {
                    shape
                        .fill(Color.backgroundPrimary(for: colorScheme))
                        .darkShadowMain1()

                }
            }
        }
    }
}
