//
//  Colours.swift
//  RhythmPace
//

import SwiftUI

extension Color {
    // Main background color
    static let appBackground = Color(hex: "3e4464")
    
    // Accent colors for elements and buttons
    static let accentYellow = Color(hex: "fcc418")
    static let accentGreen = Color(hex: "3cc45b")
    
    // Neumorphic shadows
    static let lightShadow = Color.white.opacity(0.1)
    static let darkShadow = Color.black.opacity(0.3)
    
    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    
    // Initialize Color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// Neumorphic modifier for views
struct NeumorphicStyle: ViewModifier {
    var isPressed: Bool = false
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appBackground)
                    
                    if !isPressed {
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.lightShadow, lineWidth: 1)
                            .blur(radius: 2)
                            .offset(x: -2, y: -2)
                        
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.darkShadow, lineWidth: 1)
                            .blur(radius: 2)
                            .offset(x: 2, y: 2)
                    }
                }
            )
            .shadow(color: isPressed ? Color.clear : Color.darkShadow, radius: 10, x: 5, y: 5)
            .shadow(color: isPressed ? Color.clear : Color.lightShadow, radius: 10, x: -5, y: -5)
    }
}

extension View {
    func neumorphic(isPressed: Bool = false) -> some View {
        self.modifier(NeumorphicStyle(isPressed: isPressed))
    }
}


