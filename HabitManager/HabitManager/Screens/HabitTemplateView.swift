//
//  HabitTemplateView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

struct HabitTemplateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Query private var templates: [HabitTemplate]
    
    var body: some View {
        NavigationStack {
            List {
                Section("Popular Templates") {
                    ForEach(templates.prefix(10)) { template in
                        HabitTemplateRowView(template: template) {
                            createHabitFromTemplate(template)
                        }
                    }
                }
            }
            .navigationTitle("Habit Templates")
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
    
    private func createHabitFromTemplate(_ template: HabitTemplate) {
        let habit = Habit(
            name: template.name,
            habitDescription: template.habitDescription,
            category: template.category,
            frequency: template.frequency,
            type: template.type,
            targetValue: template.targetValue,
            unit: template.unit,
            colorHex: template.colorHex,
            icon: template.icon
        )
        
        modelContext.insert(habit)
        template.usageCount += 1
        
        try? modelContext.save()
        dismiss()
    }
}
