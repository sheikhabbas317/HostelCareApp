import SwiftUI

extension Color {
    // MARK: - Brand Colors
    static let brandPrimary = Color(hex: "0052CC") // Professional Deep Blue
    static let brandSecondary = Color(hex: "00B8D9") // Modern Teal
    static let brandAccent = Color(hex: "FFAB00") // Warm Amber for highlights
    
    // MARK: - UI Colors
    static let uiBackground = Color(hex: "F4F5F7") // Light Grayish Blue for background
    static let uiSurface = Color(hex: "FFFFFF") // Pure White for cards/inputs
    static let uiTextPrimary = Color(hex: "172B4D") // Very Dark Blue for main text
    static let uiTextSecondary = Color(hex: "5E6C84") // Slate Gray for subtitles
    static let uiBorder = Color(hex: "DFE1E6") // Light border color
    
    // MARK: - Status Colors
    static let statusSuccess = Color(hex: "36B37E")
    static let statusWarning = Color(hex: "FFAB00")
    static let statusError = Color(hex: "FF5630")
    static let statusInfo = Color(hex: "6554C0")
    
    // MARK: - Hex Initialization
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
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
