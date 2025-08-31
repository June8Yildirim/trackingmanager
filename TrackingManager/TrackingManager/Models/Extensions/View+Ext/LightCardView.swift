//
//  LightCardView.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//


import SwiftUI

struct LightCardView<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(
                LightBackgroundView(shape: RoundedRectangle(cornerRadius: 15))
            )
            .padding(.horizontal)
    }
}
