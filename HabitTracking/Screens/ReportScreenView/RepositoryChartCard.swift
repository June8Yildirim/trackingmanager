//
//  RepositoryChartCard.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-01.
//

import SwiftUI

struct RepositoryChartCard<Content: View>: View {
    let title: String
    let icon: String
    var tint: Color = Ink.slate.color
    let colorScheme: ColorScheme
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            CardTitle(title: title, icon: icon, tint: tint)
            content
        }
        .identityCard(tint: tint)
    }
}
