import SwiftUI

// MARK: - Primary Button
// Pill-shaped, 56pt height, brand green. Apple HIG: min 44pt tap area guaranteed.

struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(title)
                        .font(.appHeadline)
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                isDisabled
                    ? Color.textTertiary
                    : Color.brandPrimary
            )
            .clipShape(Capsule())
            .shadow(
                color: isDisabled ? .clear : Color.brandPrimary.opacity(0.30),
                radius: 12, x: 0, y: 4
            )
        }
        .disabled(isDisabled || isLoading)
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }
}

// MARK: - Secondary Button (outlined)

struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.appSubhead)
                .foregroundStyle(Color.brandPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .overlay(
                    Capsule()
                        .strokeBorder(Color.brandPrimary, lineWidth: 1)
                )
        }
    }
}

// MARK: - Text Link Button (for paywall footer)

struct TextLinkButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.appSubhead)
                .foregroundStyle(Color.textSecondary)
                .underline()
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryButton(title: "Start Free Trial") {}
        PrimaryButton(title: "Loading...", isLoading: true) {}
        PrimaryButton(title: "Disabled", isDisabled: true) {}
        SecondaryButton(title: "Continue for Free") {}
        TextLinkButton(title: "Restore Purchases") {}
    }
    .padding()
}
