//
//  AppTheme.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

/// Paleta de cores e estilos do Daily Bread
/// Design minimalista estilo Apple
struct AppTheme {
    
    // MARK: - Colors
    struct Colors {
        // Cores Principais
        static let teal = Color(hex: "2D4F68")           // Azul Petróleo
        static let gold = Color(hex: "DD845A")           // Dourado Suave
        static let offWhite = Color(hex: "F5F3FA")       // Off White
        static let lightGray = Color(hex: "F2F2F7")      // Cinza Claro
        static let professionalGray = Color(hex: "484A60") // Cinza Profissional
        static let softBlack = Color(hex: "1C1C1E")      // Preto Suave
        
        // Cores Semânticas
        static let primary = teal
        static let accent = gold
        static let background = offWhite
        static let secondaryBackground = lightGray
        static let textPrimary = softBlack
        static let textSecondary = professionalGray
        
        // Dark Mode
        static let darkBackground = Color(hex: "000000")
        static let darkSecondaryBackground = Color(hex: "1C1C1E")
        static let darkTextPrimary = Color(hex: "FFFFFF")
        static let darkTextSecondary = Color(hex: "EBEBF5", opacity: 0.6)
    }
    
    // MARK: - Typography
    struct Typography {
        // Display
        static let largeTitle = Font.system(.largeTitle, design: .default, weight: .bold)
        static let title1 = Font.system(.title, design: .default, weight: .bold)
        static let title2 = Font.system(.title2, design: .default, weight: .semibold)
        static let title3 = Font.system(.title3, design: .default, weight: .semibold)
        
        // Body
        static let body = Font.system(.body, design: .default)
        static let bodyBold = Font.system(.body, design: .default, weight: .semibold)
        static let callout = Font.system(.callout, design: .default)
        static let caption = Font.system(.caption, design: .default)
        static let caption2 = Font.system(.caption2, design: .default)
    }
    
    // MARK: - Spacing
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
    }
    
    // MARK: - Shadows
    struct Shadow {
        static let sm = ShadowStyle(radius: 4, x: 0, y: 2)
        static let md = ShadowStyle(radius: 8, x: 0, y: 4)
        static let lg = ShadowStyle(radius: 16, x: 0, y: 8)
    }
}

struct ShadowStyle {
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Color Extension (Hex Support)
extension Color {
    init(hex: String, opacity: Double = 1.0) {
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
            opacity: opacity
        )
    }
}
