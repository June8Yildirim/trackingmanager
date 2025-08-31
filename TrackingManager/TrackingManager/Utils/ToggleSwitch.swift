//
//  ToggleSwitch.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-13.
//

import SwiftUI

struct ToggleSwitch: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(Theme.self) private var scheme

    @Binding var isOn: Bool
    var width: CGFloat = 100
    var title: String = ""

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(Color.textPrimary(for: colorScheme))
            Spacer()
            ZStack(alignment: isOn ? .trailing : .leading) {

                RoundedRectangle(cornerRadius: 20)
                    .frame(width: width, height: width / 3)
                    .foregroundColor(
                        isOn
                            ? Color.frog
                            : Color.forest
                    )
                    .overlay {
                        isOn
                            ? Text("On").font(.caption)
                                .foregroundStyle(
                                    Color.textPrimary(for: colorScheme)
                                )
                            : Text("Off")
                                .font(.caption)
                                .foregroundStyle(
                                    Color.textSecondary(for: colorScheme)
                                )
                    }

                Circle()
                    .frame(width: width / 3 - 2, height: width / 3 - 2)
                    .foregroundColor(
                        isOn ? Color.pistachio : Color.richBlack
                    )
                    .padding(2)

            }
            .animation(.bouncy(), value: isOn)
            .onTapGesture {
                isOn.toggle()
                scheme.applyScheme(
                    scheme: scheme.currentScheme == .dark ? .light : .dark
                )
            }
        }
        .padding(.horizontal, 20)

    }
}
