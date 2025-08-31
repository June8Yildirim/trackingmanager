//
//  DarkCardView.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//

import SwiftUI

struct TapBarContainerView<Content: View>: View {
    
    @Environment(\.colorScheme) private var colorScheme
    let content: Content

    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }

    var body: some View {
        // Content area
        content
//            .frame(maxWidth: .infinity )
            .background(
                SchemeBackgroundView(
                    shape: RoundedRectangle(cornerRadius: 50)
                )
            )  
    }
}
