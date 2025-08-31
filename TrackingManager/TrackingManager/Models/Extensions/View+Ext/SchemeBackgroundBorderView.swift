//
//  SchemeBackgroundBorderView.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-22.
//
import SwiftUI

struct SchemeBackgroundBorderView<S: Shape>: View {
    @Environment(\.colorScheme) private var colorScheme
    var shape: S

    var body: some View {
        shape
            .fill(Color.backgroundPrimary(for: colorScheme))
            .overlay(
                shape
                    .lightStroke())
            .frame(width: UIScreen.main.bounds.width - 30)
            .adaptiveShadowStart(for: colorScheme)
//            .adaptiveShadowEnd(for: colorScheme)
        //            .shadow(color: Color.lightStart.opacity(0.3), radius: 2, x: -3, y: -3)
        //            .shadow(color: Color.lightEnd.opacity(0.3), radius: 2, x: 3, y: 3)
    }
}
