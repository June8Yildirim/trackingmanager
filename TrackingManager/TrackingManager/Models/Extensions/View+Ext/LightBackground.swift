//
//  LightBackground.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//

import SwiftUI


struct LightBackground<S: Shape>: View {
    var isHighlighted: Bool
    var shape: S

    var body: some View {
        ZStack {
            if isHighlighted {
                shape
                    .fill(Color.antiFlashWhite)
                    .overlay(
                        shape.stroke(Color.natureTransition, lineWidth: 4)
                    )
                    .shadow(
                        color: Color.stone,
                        radius: 10,
                        x: 5,
                        y: 5
                    )
                    .shadow(color: Color.stone, radius: 10, x: -5, y: -5)
            } else {
                shape
                    .fill(Color.antiFlashWhite)
                    .shadow(color: Color.stone, radius: 10, x: 10, y: 10)
                    .shadow(
                        color: Color.stone,
                        radius: 10,
                        x: -5,
                        y: -5
                    )
            }
        }
    }
}
