import SwiftUI

// MARK: - Typography
// All fonts → SF Pro (system font, matches iOS HIG)
extension Font {
    static let appDisplay    = Font.system(size: 34, weight: .bold,     design: .default)
    static let appTitle1     = Font.system(size: 28, weight: .bold,     design: .default)
    static let appTitle2     = Font.system(size: 22, weight: .semibold, design: .default)
    static let appHeadline   = Font.system(size: 17, weight: .semibold, design: .default)
    static let appBody       = Font.system(size: 17, weight: .regular,  design: .default)
    static let appSubhead    = Font.system(size: 15, weight: .regular,  design: .default)
    static let appCaption    = Font.system(size: 12, weight: .regular,  design: .default)
    static let appLabelCaps  = Font.system(size: 11, weight: .semibold, design: .default)
    static let appMono       = Font.system(size: 12, weight: .regular,  design: .monospaced)
}

// MARK: - Spacing (8pt grid)
enum Spacing {
    static let xs:  CGFloat = 4
    static let sm:  CGFloat = 8
    static let md:  CGFloat = 16
    static let lg:  CGFloat = 24
    static let xl:  CGFloat = 32
    static let xxl: CGFloat = 48
    static let containerMargin: CGFloat = 16
}

// MARK: - Corner Radius
enum Radius {
    static let sm:   CGFloat = 8
    static let md:   CGFloat = 12
    static let lg:   CGFloat = 16
    static let xl:   CGFloat = 20
    static let full: CGFloat = 999
}

// MARK: - Shadows
struct AppShadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

extension AppShadow {
    static let card     = AppShadow(color: Color.black.opacity(0.08), radius: 8,  x: 0, y: 2)
    static let button   = AppShadow(color: Color.brandPrimary.opacity(0.30), radius: 12, x: 0, y: 4)
    static let badge    = AppShadow(color: Color.black.opacity(0.12), radius: 12, x: 0, y: 4)
}

// MARK: - View Modifiers

struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .shadow(color: AppShadow.card.color, radius: AppShadow.card.radius,
                    x: AppShadow.card.x, y: AppShadow.card.y)
    }
}

extension View {
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
}
