//
//  TapBarButton.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-24.
//



import SwiftUI

struct TapButtons: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.colorScheme) private var colorscheme

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .padding(6)
                .frame(width: 40, height: 40)
                .foregroundColor(
                    isSelected ?
                        .stone :
                            .gray
                )
        }
//        .buttonStyle(PrimaryRectDarkButtonStyle(width: 80, height: 80,cornerRadius: 50))
        .buttonStyle(EllipseButtonStyle(pressed: isSelected))
        .padding(.horizontal,10)
    }
}
