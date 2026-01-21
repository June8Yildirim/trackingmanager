//
//  Color_Ext.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import Foundation
import SwiftUI



// MARK: - Simple Color Palette Preview
struct ThemeColorPalettePreview: View {
    @Environment(\.colorScheme) private var colorScheme
     
    // Your theme-based colors array - Use Color methods
    private var colors: [(name: String, color: Color, isGradient: Bool)] {
        [
            ("Text Primary", Color.textPrimary(for: colorScheme), false),
            ("Text Secondary", Color.textSecondary(for: colorScheme), false),
            ("Text Tertiary", Color.textTertiary(for: colorScheme), false),
            ("Border", Color.border(for: colorScheme), false),
            ("Shadow (Color)", Color.shadow(for: colorScheme), false), // This uses the Color version
            ("Button Primary (Color)", Color.buttonPrimary(for: colorScheme), false), // This uses the Color version
            ("Button Secondary (Color)", Color.buttonSecondary(for: colorScheme), false), // This uses the Color version
            ("Button Tertiary", Color.buttonTertiary(for: colorScheme), false)
        ]
    }

    // Gradient colors array - Use LinearGradient methods
    private var gradientColors: [(name: String, gradient: LinearGradient)] {
        [
            ("Background Gradient Primary", Color.buttonGradient( colorScheme)),
            ("Background Gradient Secondary", Color.buttonGradient( colorScheme, isPrimary: false)),
           
            ("Shadow (Gradient)", Color.shadow(for: colorScheme)), // Use LinearGradient directly
             ("Card", LinearGradient.card(for: colorScheme))
        ]
    }
    
    var body: some View {
        ZStack {
            // Use theme-based background
            Color.backgroundPrimary(for: colorScheme)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 12) {
                        Text("THEME COLOR SYSTEM")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(Color.textPrimary(for: colorScheme))
                        
                        Text(colorScheme == .light ? "Light Mode" : "Dark Mode")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .padding(.horizontal, 20)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.backgroundSecondary(for: colorScheme))
                            )
                    }
                    .padding(.bottom, 10)
                    
                    // Solid Colors Grid
                    VStack(alignment: .leading, spacing: 15) {
                        Text("SOLID COLORS")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 15) {
                            ForEach(colors, id: \.name) { colorItem in
                                ColorCard(
                                    name: colorItem.name,
                                    color: colorItem.color,
                                    colorScheme: colorScheme
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Gradients Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("GRADIENTS")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .padding(.horizontal)
                        
                        ForEach(gradientColors, id: \.name) { gradientItem in
                            GradientCard(
                                name: gradientItem.name,
                                gradient: gradientItem.gradient,
                                colorScheme: colorScheme
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    // Usage Examples
                    VStack(alignment: .leading, spacing: 15) {
                        Text("USAGE EXAMPLES")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .padding(.horizontal)
                        
                        ThemeExampleCard(colorScheme: colorScheme)
                            .padding(.horizontal)
                    }
                    
                    // Color Info
                    VStack(alignment: .leading, spacing: 15) {
                        Text("COLOR INFO")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color.textSecondary(for: colorScheme))
                            .padding(.horizontal)
                        
                        ColorInfoCard(colorScheme: colorScheme)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical, 25)
            }
        }
        .navigationTitle("Color Palette")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Color Card Component
struct ColorCard: View {
    let name: String
    let color: Color
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 8) {
            // Color preview
            RoundedRectangle(cornerRadius: 12)
                .fill(color)
                .frame(height: 80)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.border(for: colorScheme), lineWidth: 1)
                )
            
            // Color info
            VStack(spacing: 4) {
                Text(name)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.textPrimary(for: colorScheme))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                
                Text(color.hexToString)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(Color.textTertiary(for: colorScheme))
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.backgroundSecondary(for: colorScheme))
        )
    }
}

// MARK: - Gradient Card Component
struct GradientCard: View {
    let name: String
    let gradient: LinearGradient
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Color.textPrimary(for: colorScheme))
            
            RoundedRectangle(cornerRadius: 12)
                .fill(gradient)
                .frame(height: 60)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.border(for: colorScheme), lineWidth: 1)
                )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.card(for: colorScheme))
        )
    }
}

// MARK: - Theme Example Card
struct ThemeExampleCard: View {
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(spacing: 15) {
            // Card header
            HStack {
                Circle()
                    .fill(Color.accent)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(Color.border(for: colorScheme), lineWidth: 1)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Example Card")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                    
                    Text("Using theme colors")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(Color.textSecondary(for: colorScheme))
                }
                
                Spacer()
            }
            
            // Sample text
            Text("This card demonstrates how all theme colors work together in a real interface. Notice the hierarchy and contrast.")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(Color.textTertiary(for: colorScheme))
                .multilineTextAlignment(.leading)
            
            // Sample buttons
            HStack(spacing: 12) {
                Button(action: {}) {
                    Text("Primary")
                        .font(Font.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.textPrimary(for: colorScheme))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .background(Color.buttonGradient( colorScheme))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.border(for: colorScheme), lineWidth: 1)
                )

                Button(action: {}) {
                    Text("Secondary")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.buttonSecondaryTextLight)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                      
                }
                 .background(Color.buttonGradient( colorScheme,isPrimary: false))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.border(for: colorScheme), lineWidth: 1)
                    )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.cardBackground(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.border(for: colorScheme), lineWidth: 1)
                )
        )
    }
}

// MARK: - Color Info Card
struct ColorInfoCard: View {
    let colorScheme: ColorScheme
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About This Color System")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Color.textPrimary(for: colorScheme))
            
            VStack(alignment: .leading, spacing: 8) {
                infoRow("Total Colors", "\(11) unique colors")
                infoRow("Theme Support", "Light & Dark modes")
                infoRow("Color Functions", "Dynamic theme switching")
                infoRow("Accessibility", "WCAG compliant contrast")
                infoRow("Gradients", "\(6) theme gradients")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.backgroundSecondary(for: colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.border(for: colorScheme), lineWidth: 1)
                )
        )
    }
    
    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(Color.textSecondary(for: colorScheme))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.textPrimary(for: colorScheme))
        }
    }
}

// MARK: - Preview Provider
struct ThemeColorPalettePreview_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ThemeColorPalettePreview()
                .preferredColorScheme(.light)
        }
        
        NavigationView {
            ThemeColorPalettePreview()
                .preferredColorScheme(.dark)
        }
    }
}





