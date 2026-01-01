//
//  ColorPreview.swift
//  HabitTracking
//
//  Created by Cuneyt Yildirim on 2025-12-31.
//

import SwiftUI

struct ColorPreview: View {
    @Environment(\.colorScheme) private var colorScheme
    
    let columns = [GridItem(.adaptive(minimum: 160), spacing: 16)]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Brand Colors Section
                SectionView(title: "Brand Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ColorCard(color: .yellow, name: "Yellow")
                        ColorCard(color: .orange, name: "Orange")
                        ColorCard(color: .greenYellow, name: "Green Yellow")
                        ColorCard(color: .yellowGreen, name: "Yellow Green")
                        ColorCard(color: .cyan, name: "Cyan")
                        ColorCard(color: .green, name: "Green")
                        ColorCard(color: .teal, name: "Teal")
                        ColorCard(color: .pink, name: "Pink")
                        ColorCard(color: .purple, name: "Purple")
                        ColorCard(color: .accent, name: "Accent")
                        ColorCard(color: .accentSecondary, name: "Accent Secondary")
                    }
                }
                
                // Dynamic Text Colors Section
                SectionView(title: "Dynamic Text Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        DynamicColorCard(
                            lightColor: .textPrimaryLight,
                            darkColor: .textPrimaryDark,
                            name: "Text Primary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .textSecondaryLight,
                            darkColor: .textSecondaryDark,
                            name: "Text Secondary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .textSecondaryDark,
                            darkColor: .textTertiaryDark,
                            name: "Text Tertiary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .textTertiaryDark,
                            darkColor: .textQuaternaryDark,
                            name: "Text Quaternary",
                            scheme: colorScheme
                        )
                    }
                }
                
                // Dynamic Background Colors Section
                SectionView(title: "Dynamic Background Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        DynamicColorCard(
                            lightColor: .lightBackground,
                            darkColor: .darkBackground,
                            name: "Background",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .lightBackgroundSec,
                            darkColor: .darkBackgroundSec,
                            name: "Background Secondary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .lightBackgroundTer,
                            darkColor: .darkBackgroundTer,
                            name: "Background Tertiary",
                            scheme: colorScheme
                        )
                    }
                }
                
                // Dynamic Border Colors Section
                SectionView(title: "Dynamic Border Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        DynamicColorCard(
                            lightColor: .primaryBorderLight,
                            darkColor: .primaryBorderDark,
                            name: "Primary Border",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .secondaryBorderLight,
                            darkColor: .secondaryBorderDark,
                            name: "Secondary Border",
                            scheme: colorScheme
                        )
                    }
                }
                
                // Dynamic Card Colors Section
                SectionView(title: "Dynamic Card Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        DynamicColorCard(
                            lightColor: .primaryCardLight,
                            darkColor: .primaryCardDark,
                            name: "Primary Card",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .secondaryCardLight,
                            darkColor: .secondaryCardDark,
                            name: "Secondary Card",
                            scheme: colorScheme
                        )
                    }
                }
                
                // Dynamic Shadow Colors Section
                SectionView(title: "Dynamic Shadow Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        DynamicColorCard(
                            lightColor: .primaryShadowLight,
                            darkColor: .primaryShadowDark,
                            name: "Primary Shadow",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .secondaryShadowLight,
                            darkColor: .secondaryShadowDark,
                            name: "Secondary Shadow",
                            scheme: colorScheme
                        )
                    }
                }
                
                // Dynamic Button Colors Section
                SectionView(title: "Dynamic Button Colors") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        DynamicColorCard(
                            lightColor: .buttonPrimaryLight,
                            darkColor: .buttonPrimaryDark,
                            name: "Button Primary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .buttonSecondaryLight,
                            darkColor: .buttonSecondaryDark,
                            name: "Button Secondary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .buttonTertiaryLight,
                            darkColor: .buttonTertiaryDark,
                            name: "Button Tertiary",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .buttonPrimaryTextLight,
                            darkColor: .textTertiaryDark,
                            name: "Button Primary Text",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .buttonSecondaryTextLight,
                            darkColor: .textTertiaryDark,
                            name: "Button Secondary Text",
                            scheme: colorScheme
                        )
                        DynamicColorCard(
                            lightColor: .buttonTertiaryTextLight,
                            darkColor: .textTertiaryDark,
                            name: "Button Tertiary Text",
                            scheme: colorScheme
                        )
                    }
                }
                
                // Gradient Section
                SectionView(title: "Gradients") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        GradientCard(gradient: .transparent, name: "Transparent")
                        GradientCard(gradient: .darkBackPrimary, name: "Dark Background Primary")
                        GradientCard(gradient: .lightBackPrimary, name: "Light Background Primary")
                        GradientCard(gradient: .darkBackSec, name: "Dark Background Secondary")
                        GradientCard(gradient: .lightBackSec, name: "Light Background Secondary")
                        GradientCard(gradient: .darkBackTer, name: "Dark Background Tertiary")
                        GradientCard(gradient: .lightBackTer, name: "Light Background Tertiary")
                        GradientCard(gradient: .greenToYellow, name: "Green to Yellow")
                        GradientCard(gradient: .subtleCard, name: "Subtle Card")
                        GradientCard(gradient: .darkCard, name: "Dark Card")
                        GradientCard(gradient: .accentHighlight, name: "Accent Highlight")
                        GradientCard(gradient: .buttonPrimaryGradientLight, name: "Button Primary Light")
                        GradientCard(gradient: .buttonSecondaryGradientLight, name: "Button Secondary Light")
                        GradientCard(gradient: .buttonPrimaryGradientDark, name: "Button Primary Dark")
                        GradientCard(gradient: .buttonSecondaryGradientDark, name: "Button Secondary Dark")
                    }
                }
                // Helper Function Gradients Section
                SectionView(title: "Helper Function Gradients") {
                    LazyVGrid(columns: columns, spacing: 16) {
                        GradientCard(
                            gradient: Color.backgroundPrimary(for: .light),
                            name: "Color.backgroundPrimary(.light)"
                        )
                        GradientCard(
                            gradient: Color.backgroundPrimary(for: .dark),
                            name: "Color.backgroundPrimary(.dark)"
                        )
                        GradientCard(
                            gradient: Color.backgroundSecondary(for: .light),
                            name: "Color.backgroundSecondary(.light)"
                        )
                        GradientCard(
                            gradient: Color.backgroundSecondary(for: .dark),
                            name: "Color.backgroundSecondary(.dark)"
                        )
                        GradientCard(
                            gradient: Color.backgroundTertiary(for: .light),
                            name: "Color.backgroundTertiary(.light)"
                        )
                        GradientCard(
                            gradient: Color.backgroundTertiary(for: .dark),
                            name: "Color.backgroundTertiary(.dark)"
                        )
                        GradientCard(
                            gradient: Color.backgroundTransparent(for: .light),
                            name: "Color.backgroundTransparent(.light)"
                        )
                        GradientCard(
                            gradient: Color.backgroundTransparent(for: .dark),
                            name: "Color.backgroundTransparent(.dark)"
                        )
                        GradientCard(
                            gradient: Color.transparent(for: .light),
                            name: "Color.transparent(.light)"
                        )
                        GradientCard(
                            gradient: Color.transparent(for: .dark),
                            name: "Color.transparent(.dark)"
                        )
                    }
                }
            }
        }
        
    }
}
// Helper view for sections
struct SectionView<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            content
        }
    }
}

// Rest of your existing ColorCard, DynamicColorCard, and GradientCard views remain the same
// (keeping the same implementation as in your original code)

struct ColorCard: View {
    let color: Color
    let name: String
    
    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(color)
                .frame(height: 50)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            
            Text(name)
                .font(.caption)
                .foregroundColor(.primary)
            
            Text(color.description)
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(8)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct DynamicColorCard: View {
    let lightColor: Color
    let darkColor: Color
    let name: String
    let scheme: ColorScheme
    
    var currentColor: Color {
        scheme == .light ? lightColor : darkColor
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(currentColor)
                    .frame(height: 50)
                
                // Show both variants in corners
                HStack {
                    Circle()
                        .fill(lightColor)
                        .frame(width: 20, height: 20)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    
                    Spacer()
                    
                    Circle()
                        .fill(darkColor)
                        .frame(width: 20, height: 20)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                }
                .padding(8)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
            
            Text(name)
                .font(.caption)
                .foregroundColor(.primary)
            
            Text("Current: \(scheme == .light ? "Light" : "Dark")")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(8)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct GradientCard: View {
    let gradient: LinearGradient
    let name: String
    
    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(gradient)
                .frame(height: 90)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            
            Text(name)
                .font(.caption)
                .foregroundColor(.primary)
            
            Text("LinearGradient")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(8)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct ColorPreview_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ColorPreview()
        }
        .previewDisplayName("Light Mode")
        .preferredColorScheme(.light)
        
        NavigationView {
            ColorPreview()
        }
        .previewDisplayName("Dark Mode")
        .preferredColorScheme(.dark)
    }
}
