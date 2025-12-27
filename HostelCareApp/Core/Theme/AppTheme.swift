import SwiftUI

struct AppTheme {
    // MARK: - Layout
    static let cornerRadius: CGFloat = 16
    static let cornerRadiusSmall: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 24
    static let padding: CGFloat = 20
    static let paddingSmall: CGFloat = 12
    static let paddingLarge: CGFloat = 32
    static let inputHeight: CGFloat = 56
    static let buttonHeight: CGFloat = 56
    static let cardSpacing: CGFloat = 16
    
    // MARK: - Typography
    struct Fonts {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title = Font.system(size: 24, weight: .bold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 18, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 16, weight: .regular, design: .default)
        static let bodyBold = Font.system(size: 16, weight: .semibold, design: .default)
        static let caption = Font.system(size: 14, weight: .medium, design: .default)
        static let caption2 = Font.system(size: 12, weight: .medium, design: .default)
        static let button = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let footnote = Font.system(size: 13, weight: .regular, design: .default)
    }
    
    // MARK: - Shadows
    struct Shadows {
        static let small = Color.black.opacity(0.08)
        static let medium = Color.black.opacity(0.12)
        static let large = Color.black.opacity(0.16)
        static let card = Color.black.opacity(0.06)
    }
    
    // MARK: - Gradients
    struct Gradients {
        static let primaryGradient = LinearGradient(
            colors: [Color.brandPrimary, Color.brandPrimary.opacity(0.8)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let backgroundGradient = LinearGradient(
            colors: [
                Color.uiBackground,
                Color.uiBackground.opacity(0.5),
                Color(hex: "FFFFFF")
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let cardGradient = LinearGradient(
            colors: [Color.uiSurface, Color.uiSurface.opacity(0.95)],
            startPoint: .top,
            endPoint: .bottom
        )
        
        static let successGradient = LinearGradient(
            colors: [Color.statusSuccess, Color.statusSuccess.opacity(0.8)],
            startPoint: .leading,
            endPoint: .trailing
        )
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
}
