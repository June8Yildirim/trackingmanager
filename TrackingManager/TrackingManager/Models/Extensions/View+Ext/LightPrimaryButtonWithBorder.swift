//
//  LightPrimaryButtonWithBorder.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//


import SwiftUI

struct LightPrimaryButtonWithBorder: View {
    var title: String
    var action: () -> Void
    var icon: String?
 
    var body: some View {
        Button {
            action()
        } label: {
            Label(title, systemImage: icon ?? "")
                .foregroundStyle(Color.gray)
                
        }
        .buttonStyle(LightRectButtonStyle())
    }
}
