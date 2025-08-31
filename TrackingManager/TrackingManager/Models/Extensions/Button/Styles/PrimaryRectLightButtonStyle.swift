//
//  PrimaryRectLightButtonStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//

import SwiftUI

struct PrimaryRectLightButtonStyle: ButtonStyle {
    var width: CGFloat = 220
    var height: CGFloat = 70
    var cornerRadius: CGFloat = 12
    func makeBody(configuration: Configuration) -> some View {
        return configuration.label
            .padding(30)
            .background(
                Group {
                    if configuration.isPressed {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.antiFlashWhite)
                            .frame(width: width, height: height)
                            .overlay(
                                RoundedRectangle(cornerRadius: cornerRadius)
                                    .stroke(Color.gray, lineWidth: 4)
                                    .blur(radius: 4)
                                    .frame(width: width, height: height)
                                    .offset(x: 2, y: 2)
                                    .mask(
                                        RoundedRectangle(
                                            cornerRadius: cornerRadius
                                        ).fill(
                                            LinearGradient(
                                                Color.black,
                                                Color.clear
                                            )
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: cornerRadius)
                                    .stroke(Color.white, lineWidth: 8)
                                    .frame(width: width, height: height)
                                    .blur(radius: 4)
                                    .offset(x: -2, y: -2)
                                    .mask(
                                        RoundedRectangle(
                                            cornerRadius: cornerRadius
                                        ).fill(
                                            LinearGradient(
                                                Color.clear,
                                                Color.black
                                            )
                                        )
                                    )
                            )
                    } else {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.antiFlashWhite)
                            .frame(width: width, height: height)
                            .shadow(
                                color: Color.forest,
                                radius: 10,
                                x: 10,
                                y: 10
                            )
                            .shadow(
                                color: Color.stone,
                                radius: 10,
                                x: -5,
                                y: -5
                            )
                    }
                }
            )
    }
}
