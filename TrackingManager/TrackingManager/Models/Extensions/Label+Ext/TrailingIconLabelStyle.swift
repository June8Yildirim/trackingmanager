//
//  TrailingIconLabelStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-13.
//
import SwiftUI

struct TrailingIconLabelStyle: LabelStyle {
    @Environment(\.colorScheme) private var colorScheme
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.title
            configuration.icon
        }
        .foregroundStyle(Color.textPrimary(for:colorScheme))
    }
}
