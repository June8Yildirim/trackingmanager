//
//  CustomTextField.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-13.
//
import SwiftUI

struct CustomTextField: View {
    @Environment(\.colorScheme) private var colorScheme
    var placeholder: String = ""
    @Binding var field: String
    var isDisabled: Bool?

    var body: some View {

        VStack(alignment: .leading) {
            Text(placeholder)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
                .font(.body)
                .fontWeight(.bold)
            TextField(placeholder, text: $field, axis: .vertical)
                .scrollContentBackground(.hidden)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .multilineTextAlignment(.leading)
                .lineLimit(1...2)
                .textFieldStyle(InlineShadowEffect())
                .disabled(isDisabled ?? false)
        }
        .padding(.horizontal, 10)
        .padding(.bottom, 10)
    }
}

