//
//  ColorPreview.swift
//  AssignmentManager
//
//  Created by Cuneyt Yildirim on 2025-08-22.
//

import SwiftUI

struct ColorPreview: View {
    @Environment(\.colorScheme) private var colorScheme

    let columns = [GridItem(.adaptive(minimum: 160), spacing: 16)]

    var body: some View {
        
        ScrollView {
            LazyVGrid(columns: columns, spacing: 20) {
                // Static Colors
                Group {
                    ColorCard(color: .richBlack, name: "Rick Black")
                    ColorCard(color: .darkGreen, name: "Dark Green")
                    ColorCard(color: .bangledeshGreen, name: "Bangledesh Green")
                    ColorCard(
                        color: .mountainMeadow,
                        name: "Mountain Meadow"
                    )
                    ColorCard(color: .caribbeanGreen, name: "Carribbean Green")
                    ColorCard(color: .antiFlashWhite, name: "Anti-Flash White")
                    ColorCard(color: .pine, name: "Pine")
                    ColorCard(color: .basil, name: "Basil")
                    ColorCard(color: .forest, name: "Forest")
                    ColorCard(color: .frog, name: "Frog")
                    ColorCard(color: .mint, name: "mint")
                    ColorCard(color: .stone, name: "Stone")
                    ColorCard(color: .primaryBorderDark, name: "Primary Dark border")
                    ColorCard(color: .primaryBorderLight, name: "Secondary light border")
                    ColorCard(color: .secondaryBorderDark, name: "Secondary Dark border")
                    ColorCard(color: .secondaryBorderLight, name: "Secondary Light Border")
                    ColorCard(color: .primaryCardDark, name: "Pri Card Dark")
                    ColorCard(color: .primaryCardLight, name: "Pri Card Light")
                    ColorCard(color: .secondaryCardDark, name: "Sec Card Dark")
                    ColorCard(color: .secondaryCardLight, name: "Sec Card Light")
                    ColorCard(color: .primaryShadowDark, name: "Pri Shadow Dark")
                    ColorCard(color: .primaryShadowLight, name: "Pri Shadow Light")
                    ColorCard(color: .secondaryShadowDark, name: "Sec Shadow Dark")
                    ColorCard(color: .secondaryShadowLight, name: "Sec Shadow Light")
                   
                }

                // Dynamic Colors (showing both light/dark variants)
                Group {
//                    DynamicColorCard(
//                        lightColor: .gradStart(for: .light),
//                        darkColor: .gradStart(for: .dark),
//                        name: "gradStart",
//                        scheme: colorScheme
//                    )

                   
                }

                // Gradients
                Group {
                    
                     GradientCard(
                         gradient: LinearGradient.emeraldJourney,
                         name: "Emarald Journey"
                     )
                    GradientCard(
                        gradient: LinearGradient.darkBackPrimary,
                        name: "Dark Background Primary"
                    )   
                    GradientCard(
                        gradient: LinearGradient.darkBackSec,
                        name: "Dark Background Secondary"
                    )
                   
                    GradientCard(
                        gradient: LinearGradient.darkBackTer,
                        name: "Dark Background Tertiary"
                    )
                    GradientCard(
                        gradient: LinearGradient.lightBackSec,
                        name: "Light Background Secondary"
                    )
                   
                    GradientCard(
                        gradient: LinearGradient.lightBackTer,
                        name: "Light Background Tertiary"
                    )
                   
                    GradientCard(
                        gradient: LinearGradient.lightBackPrimary,
                        name: "Light Background Primary"
                    )
                   
                    GradientCard(
                        gradient: LinearGradient.caribbeanWaves,
                        name: "Carribean Waves"
                    )
                    GradientCard(
                        gradient: LinearGradient.natureTransition,
                        name: "Nature Transition"
                    )
                    GradientCard(
                        gradient: LinearGradient.yellowToCream,
                        name: "Yellow to Cream"
                    )
                    GradientCard(
                        gradient: LinearGradient.greenToYellow,
                        name: "Green to Yellow"
                    )
                   
                    GradientCard(
                        gradient: LinearGradient.greenToYellowSmooth,
                        name: "greenToYellowSmooth"
                    )
                    GradientCard(
                        gradient: LinearGradient.greenToSoftYellow,
                        name: "greenToSoftYellow"
                    )
                   
                    GradientCard(
                        gradient: LinearGradient.green130deg,
                        name: "greenToSoftYellow"
                    )
                 
                    GradientCard(
                        gradient: LinearGradient.green301deg,
                        name: "greenToSoftYellow"
                    )
                 
                    GradientCard(
                        gradient: LinearGradient.green128deg,
                        name: "greenToSoftYellow"
                    )
                 
                    GradientCard(
                        gradient: LinearGradient.freshMintToTeal,
                        name: "greenToSoftYellow"
                    )
                  
                 
                   
                }
            }
            .padding()
        }
        .navigationTitle("Color Palette")
    }
}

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
