//
//  AddHabitView.swift
//  TrackingManager
//
//  Created by Cuneyt Yildirim on 2025-08-25.
//

import SwiftUI
import SwiftData

struct AddHabitView: View {
    @Environment(Theme.self) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var selectedTaskType: HabitType = .regular
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.backgroundPrimary(for: colorScheme)
                .ignoresSafeArea()
            VStack{
                Picker("Task Type", selection: $selectedTaskType) {
                    ForEach(HabitType.allCases, id: \.self) {
                        type in
                        Text(type.name)
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
                if selectedTaskType == .regular {
                    NewHabitCreation()
                }else{
                    NewTask()
                }
                
            }
        }

    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, configurations: config)
    AddHabitView()
        .environment(Theme())
        .environment(Toaster())
        .modelContainer(container)
        .preferredColorScheme(.dark)
}

struct IconListPopup: View {

    var body: some View {

    }
}
struct Checkbox: View {
    @Binding var isChecked: Bool

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isChecked.toggle()
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(isChecked ? Color.blue : Color.gray, lineWidth: 2)
                    .frame(width: 24, height: 24)

                if isChecked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.blue)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
