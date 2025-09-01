//
//  ColorPickerView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Color Picker View

struct ColorPickerView: View {
    @Binding var selectedColor: Color
    @Environment(\.dismiss) private var dismiss
    
    private let colorOptions: [Color] = [
        .red, .orange, .yellow, .green, .mint, .teal, .cyan, .blue,
        .indigo, .purple, .pink, .brown, .gray, .black,
        Color(red: 1.0, green: 0.3, blue: 0.3),
        Color(red: 0.3, green: 0.7, blue: 1.0),
        Color(red: 0.6, green: 0.4, blue: 0.9),
        Color(red: 1.0, green: 0.6, blue: 0.0)
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Color Preview
                VStack(spacing: 12) {
                    Circle()
                        .fill(selectedColor)
                        .frame(width: 80, height: 80)
                        .shadow(radius: 4)
                    
                    Text("Selected Color")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                // Color Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                    ForEach(Array(colorOptions.enumerated()), id: \.offset) { index, color in
                        Button(action: {
                            selectedColor = color
                        }) {
                            Circle()
                                .fill(color)
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Circle()
                                        .stroke(Color.primary, lineWidth: selectedColor == color ? 3 : 0)
                                )
                                .shadow(radius: 2)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
                
                // Custom Color Picker
                ColorPicker("Custom Color", selection: $selectedColor, supportsOpacity: false)
                    .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Choose Color")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
