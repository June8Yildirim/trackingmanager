//
//  SchemeCardBorderedView.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-22.
//

import SwiftUI

struct SchemeCardBorderedView<Content: View>: View {

    let content: Content

    init(
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
    }

    var body: some View {
        // Content area
        content
            .padding(10)
            .frame(maxWidth: .infinity )
            .background(
                SchemeBackgroundBorderView(
                    shape: RoundedRectangle(cornerRadius: 10)
                )
            )
            .padding(.horizontal)
    }
}
