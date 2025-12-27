import SwiftUI

extension View {
    func cardStyle() -> some View {
        self
            .background(Color.uiSurface)
            .cornerRadius(AppTheme.cornerRadius)
            .shadow(color: AppTheme.Shadows.card, radius: 8, x: 0, y: 2)
    }
    
    func primaryCardStyle() -> some View {
        self
            .background(AppTheme.Gradients.cardGradient)
            .cornerRadius(AppTheme.cornerRadius)
            .shadow(color: AppTheme.Shadows.medium, radius: 12, x: 0, y: 4)
    }
    
    func sectionHeader() -> some View {
        self
            .font(AppTheme.Fonts.headline)
            .foregroundColor(.uiTextPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppTheme.padding)
            .padding(.vertical, AppTheme.Spacing.sm)
    }
}

