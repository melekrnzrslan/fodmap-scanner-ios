import SwiftUI

// MARK: - Color Palette
// Source of truth: DESIGN.md (VitalScan FODMAP design system)
extension Color {

    // MARK: Brand / Primary
    static let brandPrimary     = Color(hex: "2D8B6E")   // buttons, active states
    static let brandDark        = Color(hex: "006950")   // pressed, navigation
    static let brandLight       = Color(hex: "E8F5F0")   // tinted backgrounds

    // MARK: Backgrounds / Surfaces
    static let appBackground         = Color(hex: "FCFAFB")
    static let surfaceCard           = Color(hex: "F7F7F7")
    static let surfaceInput          = Color(hex: "F0F0F0")
    static let surfaceContainerLow   = Color(hex: "F6F3F5")
    static let surfaceContainer      = Color(hex: "F0EDEF")
    static let surfaceContainerHigh  = Color(hex: "EAE7EA")

    // MARK: Status — Traffic Light System
    static let statusSafe        = Color(hex: "34C759")
    static let statusSafeBg      = Color(hex: "E8F8EE")
    static let statusCaution     = Color(hex: "FF9500")
    static let statusCautionBg   = Color(hex: "FFF4E5")
    static let statusAvoid       = Color(hex: "FF3B30")
    static let statusAvoidBg     = Color(hex: "FFEBEA")
    static let statusUnknown     = Color(hex: "8E8E93")
    static let statusUnknownBg   = Color(hex: "F2F2F7")

    // MARK: Text
    static let textPrimary      = Color(hex: "1B1B1D")
    static let textSecondary    = Color(hex: "3E4944")
    static let textTertiary     = Color(hex: "AEAEB2")
    static let textOnBrand      = Color.white

    // MARK: Borders / Dividers
    static let separator        = Color(hex: "E5E5EA")
    static let outlineVariant   = Color(hex: "BEC9C2")

    // MARK: Premium / Lock
    static let premiumGold      = Color(hex: "FF9F0A")

    // MARK: Error
    static let appError         = Color(hex: "FF3B30")
}

// MARK: - Hex Initialiser
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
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
