//
//  LightPrimaryButtonWithEffect.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//


import SwiftUI

struct LightPrimaryButtonWithEffect: View {
    var title: String
    var action: () -> Void
    var icon: String?


    // Usage:
  
    var body: some View {
        Button {
            action()
        } label: {
            Label(title, systemImage: icon ?? "")
                .foregroundStyle(Color.gray)
                
        }
        .buttonStyle(PrimaryRectLightButtonStyle())
    }
}
