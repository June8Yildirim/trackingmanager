//
//  DarkBackground.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//
import SwiftUI

struct SchemeBackground<S: Shape>: View {
    @Environment(\.colorScheme) private var colorScheme
    var isHighlighted: Bool
    var shape: S

    var body: some View {
        ZStack {
            if isHighlighted {
                shape
                    .fill(Color.backgroundPrimary(for: colorScheme))
                    .overlay(
                        shape.stroke(Color.natureTransition, lineWidth: 4)
                    )
                    .shadow(color: Color.forest, radius: 10, x: 5, y: 5)
                    .shadow(color: Color.frog, radius: 10, x: -5, y: -5)
            } else {
                shape
                    .fill(Color.backgroundPrimary(for: colorScheme))
                    .overlay(shape.stroke(Color.forest, lineWidth: 4))
                    .shadow(color: Color.frog, radius: 10, x: -10, y: -10)
                    .shadow(color: Color.frog, radius: 10, x: 10, y: 10)
            }
        }
    }
}
