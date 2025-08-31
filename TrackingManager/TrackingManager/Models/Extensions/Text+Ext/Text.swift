//
//  Text+Ext.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-21.
//

import SwiftUI


extension Text {

    func viewHeader(for scheme: ColorScheme) -> some View {
           self
               .font(.title)
               .foregroundStyle(Color.textPrimary(for:scheme))
               .fontWeight(.bold)
       }
    func titleHeader(for scheme: ColorScheme) -> some View {
           self
               .font(.title2)
               .foregroundStyle(Color.textPrimary(for:scheme))
               .fontWeight(.semibold)
       }
    func sectionHeader(for scheme: ColorScheme) -> some View {
           self
               .font(.title2)
               .foregroundStyle(Color.textPrimary(for:scheme))
               .fontWeight(.semibold)
       }
    
    
}
