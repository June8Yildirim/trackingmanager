//
//  Toaster.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2026-01-15.
//

import SwiftUI

@Observable
class Toaster {
    var isSidebarVisible: Bool = false
    var isToasterVisible: Bool = false
    var message: String = ""
    var header: String = ""
    var toastType: ToastType = .info

    func createToaster(head: String, msg: String, type: ToastType) {
        isToasterVisible = true
        message = msg
        header = head
        toastType = type
    }
}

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
    
    var color: Color {
        switch self {
        case .success:
            return .green
        case .error:
            return .red
        case .warning:
            return .yellow
        case .info:
            return .blue
        }
    }
}
struct ToastNotification: View {
    @Environment(Toaster.self) private var toaster
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    var header: String
    var message: String
    var toast: ToastType
    var disappearNanoSec: UInt64 = 2_000_000_000

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(header)
                .font(.title3)
                .bold()
            
                .foregroundStyle(toast.color)
            Text(message)
                .font(.title3)
                .fontWeight(.thin)
                .foregroundStyle(toast.color)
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
                    .padding(10)
                }
                .buttonStyle(.plain)
                .background(toast.color)
                .border(Color.border(for: colorScheme), width: 2)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.backgroundPrimary(for: colorScheme))
        .overlay{
            RoundedRectangle(cornerRadius: 12)
                .stroke(toast.color, lineWidth: 3)
        }
        .cornerRadius(12)
        .padding(.horizontal, 20)
        .onAppear {
            Task {
                try? await Task.sleep(nanoseconds: disappearNanoSec)  // 2 seconds
                withAnimation {
                    toaster.isToasterVisible = false
                }
            }
        }
        .transition(.move(edge: .trailing).combined(with: .opacity))  .animation(
            .spring(response: 0.6, dampingFraction: 0.8),
            value: toaster.isToasterVisible
        )
    }
}

#Preview {
    NavigationView {
        VStack {
            ToastNotification(header: "Test", message: "This is a test", toast: .error)
                .environment(
                    Toaster()
                )
            Spacer()
        }
    }
}
