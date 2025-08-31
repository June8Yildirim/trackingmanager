//
//  DarkToggleStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//
import SwiftUI


struct DarkToggleStyle<S: Shape>: ToggleStyle {
    var shape: S
    var padding: CGFloat = 20
    func makeBody(configuration: Self.Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            configuration.label
                .padding(padding)
                .contentShape(shape)
        }
        .background(
            SchemeBackground(isHighlighted: configuration.isOn, shape: shape)
        )
    }
}
