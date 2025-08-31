//
//  DarkBackgroundView.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//

import SwiftUI

struct SchemeBackgroundView<S: Shape>: View {
    @Environment(\.colorScheme) private var colorScheme
    var shape: S
    var distanceHorizontalEdge: CGFloat = 30

    var body: some View {
        shape
            .fill(Color.backgroundPrimary(for: colorScheme))
            .overlay(
                shape
                    .darkStroke().opacity(0.6) 
            )
            .frame(width: UIScreen.main.bounds.width - distanceHorizontalEdge) 
            .adaptiveShadowStart(for: colorScheme)
    }
}
 
