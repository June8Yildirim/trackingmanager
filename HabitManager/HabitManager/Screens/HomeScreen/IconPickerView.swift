//
//  IconPickerView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Icon Picker View

struct IconPickerView: View {
    @Binding var selectedIcon: String
    @Environment(\.dismiss) private var dismiss
    
    private let iconCategories = [
        "General": ["checkmark.circle.fill", "star.fill", "heart.fill", "target", "flag.fill"],
        "Health": ["heart.circle.fill", "cross.fill", "pills.fill", "stethoscope", "thermometer"],
        "Fitness": ["figure.run", "figure.walk", "dumbbell.fill", "bicycle", "sportscourt.fill"],
        "Learning": ["book.fill", "graduationcap.fill", "pencil", "lightbulb.fill", "brain.head.profile"],
        "Productivity": ["checkmark.square.fill", "clock.fill", "calendar", "folder.fill", "laptopcomputer"],
        "Mindfulness": ["leaf.fill", "moon.fill", "sun.max.fill", "sparkles", "om"],
        "Social": ["person.2.fill", "phone.fill", "message.fill", "envelope.fill", "party.popper.fill"],
        "Finance": ["dollarsign.circle.fill", "creditcard.fill", "chart.line.uptrend.xyaxis", "banknote.fill", "piggybank.fill"],
        "Creativity": ["paintbrush.fill", "camera.fill", "music.note", "theatermasks.fill", "pencil.and.outline"]
    ]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(iconCategories.keys.sorted()), id: \.self) { category in
                    Section(category) {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                            ForEach(iconCategories[category] ?? [], id: \.self) { icon in
                                Button(action: {
                                    selectedIcon = icon
                                    dismiss()
                                }) {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundColor(selectedIcon == icon ? .white : .primary)
                                        .frame(width: 44, height: 44)
                                        .background(selectedIcon == icon ? Color.blue : Color(.systemGray6))
                                        .cornerRadius(8)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Choose Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

