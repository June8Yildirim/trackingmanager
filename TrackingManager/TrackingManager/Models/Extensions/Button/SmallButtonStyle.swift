//
//  SmallButtonStyle.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-22.
//
import SwiftUI

struct SmallButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) var colorScheme
    func makeBody(configuration: Configuration) -> some View {
      
        return configuration.label
            .background(
                Group {
                    if configuration.isPressed {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.backgroundPrimary(for: colorScheme))
                            .frame(width: 100, height: 45)
                            .overlay {
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.textQuaternary(for: colorScheme), lineWidth: 3)
                                    .blur(radius: 2)
                                    .offset(x: -1, y: -2)
                            }
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.backgroundPrimary(for: colorScheme))
                        
                        .frame(width: 100, height: 45)
                        .adaptiveShadowStart(for: colorScheme) 
                    }
                }
            )
            .padding(.vertical,12)
            .foregroundStyle(Color.textPrimary(for: colorScheme))
    }
}
