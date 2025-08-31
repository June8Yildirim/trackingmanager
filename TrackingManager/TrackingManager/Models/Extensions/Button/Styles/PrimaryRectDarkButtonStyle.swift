//
//  PrimaryRectDarkButtonStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//
import SwiftUI

struct PrimaryRectDarkButtonStyle: ButtonStyle {
    var width: CGFloat = 220
    var height: CGFloat = 70
    var cornerRadius: CGFloat = 12
    var darkBackgroundColor: Color = .gray  // Custom dark background color

    func makeBody(configuration: Configuration) -> some View {
        return configuration.label
            .padding(20)
            .background(
                Group {
                    if configuration.isPressed {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(darkBackgroundColor)
                            .frame(width: width, height: height)
                            .overlay(
                                RoundedRectangle(cornerRadius: cornerRadius)
                                    .stroke(
                                        Color.black.opacity(0.8),
                                        lineWidth: 2
                                    )
                                    .blur(radius: 1)
                                    .frame(width: width, height: height)
                                    .offset(x: 3, y: -3)
                                    .mask(
                                        RoundedRectangle(
                                            cornerRadius: cornerRadius
                                        ).fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    .black, .clear,
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: cornerRadius)
                                    .stroke(
                                        Color.darkGreen.opacity(0.6),
                                        lineWidth: 6
                                    )
                                    .frame(width: width, height: height)
                                    .blur(radius: 4)
                                    .offset(x: -2, y: -2)
                                    .mask(
                                        RoundedRectangle(
                                            cornerRadius: cornerRadius
                                        ).fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    .clear, .black,
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    )
                            )
                    } else {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(darkBackgroundColor)
                            .frame(width: width, height: height)
                            .shadow(
                                color: .black.opacity(0.8),
                                radius: 10,
                                x: 8,
                                y: 8
                            )
                            .shadow(
                                color: .darkGreen.opacity(0.4),
                                radius: 10,
                                x: -6,
                                y: -6
                            )
                    }
                }
            )
    }
}
