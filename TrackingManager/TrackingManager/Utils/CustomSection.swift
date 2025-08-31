//
//  CustomTextField.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-13.
//
import SwiftUI

struct CustomSection<Header: View, Footer: View, Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme

    let header: Header?
    let footer: Footer?
    private let content: Content

    init(
        @ViewBuilder header: () -> Header? = { nil },
        @ViewBuilder footer: () -> Footer? = { nil },
        @ViewBuilder content: () -> Content
    ) {
        self.header = header()
        self.footer = footer()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let header = header {
                header
                    .padding(10)
                    .background(
                        Color.backgroundTertiary(for: colorScheme)
                    )
                    .cornerRadius(12)
                    .padding(.horizontal, 10)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
            }

            content
                .listRowSpacing(0)
                .listRowBackground(
                    Color.clear
                )
                .padding(6)
                .background(
                    Color.backgroundPrimary(for: colorScheme)
                )
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.border(for: colorScheme), lineWidth: 4)
                )

            if let footer = footer {
                footer
                    .padding(10)
                    .foregroundStyle(Color.textSecondary(for: colorScheme))
                    .font(.caption)
            }
        }
    }
}

//// MARK: - Convenience Initializers
extension CustomSection where Header == Text, Footer == Never {
    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.header = Text(title)
            .font(.headline)
            .foregroundColor(.primary)
        self.footer = nil
        self.content = content()
    }
}

extension CustomSection where Footer == Never {
    init(@ViewBuilder header: () -> Header, @ViewBuilder content: () -> Content)
    {
        self.header = header()
        self.footer = nil
        self.content = content()
    }
}

extension CustomSection where Header == Never, Footer == Never {
    init(@ViewBuilder content: () -> Content) {
        self.header = nil
        self.footer = nil
        self.content = content()
    }
}

// MARK: - Usage Examples
struct CustomSectionExamples: View {
    @Environment(\.colorScheme) private var colorScheme
    var body: some View {
        ZStack {
            Color.backgroundPrimary(for: colorScheme)

            ScrollView {
                VStack(spacing: 20) {
                    // Basic usage with header text

                    // With custom header view
                    CustomSection(
                        header: {
                            HStack {
                                Text("Statistics")
                                    .font(.headline)
                                Spacer()
                                Button("See All") {}
                                    .font(.caption)
                            }
                        },
                        content: {
                            HStack {
                                StatView(count: 42, label: "TESTX", color: .red)
                            }
                        }
                    )

                    // With header and footer
                    CustomSection(
                        header: {
                            Text("Settings")
                                .font(.headline)
                        },
                        footer: {
                            Text("Last updated: Today")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        },
                        content: {
                            Toggle("Notifications", isOn: .constant(true))
                            Toggle("Dark Mode", isOn: .constant(false))
                            Toggle("Auto Sync", isOn: .constant(true))
                        }
                    )

                    // Header only
                    CustomSection(
                        header: {
                            HStack {
                                Text("Recent Activity")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: "chart.bar")
                            }
                        },
                        content: {
                            ActivityRow(
                                icon: "figure.run",
                                title: "Morning Run",
                                value: "5.2 km"
                            )
                            ActivityRow(
                                icon: "book.fill",
                                title: "Reading",
                                value: "45 min"
                            )
                            ActivityRow(
                                icon: "dumbbell.fill",
                                title: "Workout",
                                value: "30 min"
                            )
                        }
                    )

                    // No header, just content
                    CustomSection {
                        HStack {
                            Image(systemName: "info.circle")
                            Text(
                                "This is an informational section without a header"
                            )
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Custom Section Examples")
        }
    }
}

struct ActivityRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Preview
struct CustomSection_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            CustomSectionExamples()
                .preferredColorScheme(.dark)
        }
    }
}
