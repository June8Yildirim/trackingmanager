//
//  HabitFiltersView.swift
//  HabitManager
//
//  Created by Cuneyt Yildirim on 2025-08-30.
//
import SwiftData
import SwiftUI
import Foundation

// MARK: - Filters View

struct HabitFiltersView: View {
    @Binding var selectedCategory: HabitCategory?
    @Binding var selectedFrequency: HabitFrequency?
    @Binding var showingCompletedOnly: Bool
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        Text("All Categories").tag(HabitCategory?.none)
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            Label(category.displayName, systemImage: category.icon)
                                .tag(HabitCategory?.some(category))
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Frequency") {
                    Picker("Frequency", selection: $selectedFrequency) {
                        Text("All Frequencies").tag(HabitFrequency?.none)
                        ForEach(HabitFrequency.allCases, id: \.self) { frequency in
                            Text(frequency.displayName).tag(HabitFrequency?.some(frequency))
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Status") {
                    Toggle("Show Completed Only", isOn: $showingCompletedOnly)
                }
                
                Section {
                    Button("Reset All Filters") {
                        selectedCategory = nil
                        selectedFrequency = nil
                        showingCompletedOnly = false
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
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
