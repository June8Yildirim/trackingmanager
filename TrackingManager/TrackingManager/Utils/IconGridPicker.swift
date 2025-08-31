//
//  IconGridPicker.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-25.
//
import SwiftUI


struct IconPicker: View {
    @Binding var selectedIcon: String
    
    var body: some View {
        Picker("Select Icon", selection: $selectedIcon) {
            ForEach(habitIcons, id: \.self) { icon in
                Label(icon, systemImage: icon)
                    .tag(icon)
            }
        }
        .pickerStyle(.segmented)
    }
}

// Or in a grid picker
struct IconGridPicker: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedIcon: String
    @Binding var isVisible: Bool
    let columns = [GridItem(.adaptive(minimum: 60))]
    
    var body: some View {
        ScrollView{
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(habitIcons, id: \.self) { icon in
                    Button {
                        selectedIcon = icon
                        isVisible.toggle()
                    } label: {
                        Image(systemName: icon)
                            .font(.title2)
                            .foregroundColor(selectedIcon == icon ? Color.textSecondary(for: colorScheme)  : Color.textTertiary(for: colorScheme))
                            .frame(width: 50, height: 50)
                            .background(
                                Circle()
                                    .fill(selectedIcon == icon ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                            )
                    }
                }
            }
        }
        .padding()
        .background(Color.backgroundPrimary(for: colorScheme))
        .cornerRadius(12)
        .frame(width:UIScreen.main.bounds.width - 20, height: 400)
        
    }
}

#Preview{
    IconGridPicker(selectedIcon: .constant("house"),isVisible: .constant(true))
}
