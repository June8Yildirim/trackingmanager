//
//  Color+Ext.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-08.
//

import Foundation
import SwiftUI
 
extension Shape {
    func lightStroke() -> some View {
        self.stroke(Color.gray.opacity(0.3), lineWidth: 5)
            .blur(radius: 2)
            .offset(x: 2, y: 2)
    }
    func lightStroke1() -> some View {
        self.stroke(Color.gray.opacity(0.3), lineWidth: 5)
            .blur(radius: 2)
            .offset(x: 2, y: 2)
    }
    func lightStroke2() -> some View {
        self.stroke(Color.gray.opacity(0.3), lineWidth: 5)
            .blur(radius: 4)
            .offset(x: -2, y: -2)
    }
    func darkStroke() -> some View {
        self.stroke(Color.caribbeanGreen, lineWidth: 2)
    }

    func schemeStroke(for scheme: ColorScheme) -> some View {
        Group {
            if scheme == .dark {
                self.darkStroke()
            } else {
                self.lightStroke()
            }
        }
    }
}
 
