//
//  SectionStyle.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-28.
//

import SwiftUI

struct SectionStyle<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content
    
    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }
    var body: some View {
        content
            .listRowSpacing(0)
            .listRowBackground(
                Color.clear
            )
            .padding(6)
            .background(
                Color.backgroundTertiary(for: colorScheme)
            )
            .foregroundStyle(Color.textPrimary(for: colorScheme))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.border(for: colorScheme), lineWidth: 4)
            )
    }
}
