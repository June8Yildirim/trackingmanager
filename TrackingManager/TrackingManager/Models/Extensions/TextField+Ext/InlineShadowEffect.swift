//
//  InlineShadowEffect.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-22.
//
import SwiftUI

struct InlineShadowEffect: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.system(size: 18, weight: .regular))
            .foregroundColor(Color.stone)
            .fontWeight(.semibold)  // Light text for dark background
            .padding(.horizontal, 26)
            .frame(height: 60)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.black, lineWidth: 4)  // Dark base color
                    .blur(radius: 4)
                    .offset(x: 4, y: 4)
                    .mask {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray, lineWidth: 3)
                    ).blur(radius: -2)
                    .offset(x: -2, y: -2)
                    .mask {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.black)
                    }
            )
    }
}
