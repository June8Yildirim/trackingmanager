//
//  TabBarButton+Style.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-31.
//

import SwiftUI
//
//struct TabBarButton_Style: View {
//    var body: some View {
//        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
//    }
//}
//
//#Preview {
//    TabBarButton_Style()
//}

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
