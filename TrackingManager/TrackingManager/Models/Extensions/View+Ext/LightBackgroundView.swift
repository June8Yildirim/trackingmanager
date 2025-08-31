//
//  LightBackgroundView.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//


import SwiftUI
struct LightBackgroundView<S: Shape>: View {
    var shape: S

    var body: some View {
        shape
            .fill(Color.antiFlashWhite)
            .overlay(
                shape
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
            .frame(width: UIScreen.main.bounds.width - 30)
            .shadow(
                color: Color.black.opacity(0.2),
                radius: 10,
                x: 10,
                y: 10
            )
            .shadow(
                color: Color.white.opacity(0.7),
                radius: 10,
                x: -5,
                y: -5
            )
    }
}
