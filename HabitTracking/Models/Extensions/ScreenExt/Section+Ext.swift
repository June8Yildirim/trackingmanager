//
//  Section+Ext.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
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
            .padding(2)
            .background(
                Color.backgroundTertiary(for: colorScheme)
            )
            .foregroundStyle(Color.textPrimary(for: colorScheme))
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.border(for: colorScheme), lineWidth: 1)
                    .padding(2)
            )
    }
}
