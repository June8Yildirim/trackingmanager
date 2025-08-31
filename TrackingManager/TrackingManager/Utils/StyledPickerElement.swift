//
//  StyledPickerElement.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-19.
//

import SwiftUI

struct StyledColorPicker: View { 
    @Environment(\.colorScheme) private var colorScheme
    @Binding var selectedColor: Color
    var title: String = "Select Color"

    var body: some View {

        HStack {
            ColorPicker(title, selection: $selectedColor)
                .font(.body)
                .padding()
                .background(Color.backgroundPrimary(for: colorScheme))
            //                    .darkBackgroundGradient)
            Text("\(selectedColor.toHexString)")
                .padding()
                .background(selectedColor)
        }
        .frame(width: UIScreen.main.bounds.width - 30, height: 50)
        
        .foregroundStyle(Color.forest)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .schemeStroke(for: colorScheme)
            //                .stroke(Color.blueGradient, lineWidth: 3)
        ) .adaptiveShadowStart(for: colorScheme)
        .padding(.bottom, 12)

    }
}
 
