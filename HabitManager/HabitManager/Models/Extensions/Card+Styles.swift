//
//  Card+Styles.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//

import SwiftUI


struct PrimaryCardStyle<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content
    
    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }
    var body: some View {
        content
        
        .padding(10)
        .background(
            // Deep Forest Gradient Background
            LinearGradient.darkBackPrimary
                .cornerRadius(14)
        )
        .overlay(
            // Anti-Flash White Border with subtle glow
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.antiFlashWhite.opacity(0.4),
                            Color.antiFlashWhite.opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3.5
                )
        )
        .shadow(
            color: Color.pistachio.opacity(0.5),
            radius: 4,
            x: 0,
            y: 4
        )
         .frame(maxWidth: .infinity)
        .padding(.horizontal, 6)
    }
}
struct GradientCardViewStyle<Content:View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }
    
    var body: some View {
        content
        .padding(10)
        .background(
            // Deep Forest Gradient Background
            LinearGradient.darkBackPrimary
                .cornerRadius(16)
        )
        .overlay(
            // Anti-Flash White Border
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.antiFlashWhite.opacity(0.3), lineWidth: 1.5)
        )
        .shadow(
            color: Color.pistachio.opacity(0.4),
            radius: 8,
            x: 0,
            y: 4
        )
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 2)
    }
}
