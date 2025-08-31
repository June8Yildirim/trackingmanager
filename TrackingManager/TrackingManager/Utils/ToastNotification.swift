//
//  ToastNotification.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-18.
//

import SwiftUI
enum ToastType:String, CaseIterable {
    case success
    case error
    case warning
    case info
}
struct ToastNotification: View {
    @Environment(Toaster.self) private var toaster
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    var header: String
    var message: String
    var type: ToastType
    var disappearNanoSec: UInt64 = 2_000_000_000

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(header)
                .font(.title3)
                .bold()
            
                .foregroundStyle(Color.textPrimary(for: colorScheme))
            Text(message)
                .font(.title3)
                .fontWeight(.thin)
            
                .foregroundStyle(Color.textPrimary(for: colorScheme))
            HStack {
                Spacer()

                Button(
                    action: {
                        toaster.isToasterVisible.toggle()
                    }
                ) {
                    Label(
                        "OK",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.system(size: 12))
                    
                        .foregroundStyle(Color.textPrimary(for: colorScheme))
                }
                .buttonStyle(.bordered)
                .border(Color.border(for: colorScheme), width: 2)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.backgroundPrimary(for: colorScheme))
        .cornerRadius(12)
        .padding(.horizontal, 2)
        .onAppear {
            Task {
                try? await Task.sleep(nanoseconds: disappearNanoSec)  // 2 seconds
                withAnimation {
                    toaster.isToasterVisible = false
                }
            }
        }
        .transition(.move(edge: .trailing).combined(with: .opacity))
        .zIndex(100)
    }
}

#Preview {
    NavigationView {
        VStack {
            ToastNotification(header: "Test", message: "This is a test", type: .info)
                .environment(
                    Toaster()
                )
            Spacer()
        }
    }
}
