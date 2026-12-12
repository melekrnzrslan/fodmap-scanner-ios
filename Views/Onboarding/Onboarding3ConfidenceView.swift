import SwiftUI

// MARK: - Onboarding Screen 3: "Finally, shop without fear."
// Final screen. CTA unlocks paywall; secondary continues free.

struct Onboarding3ConfidenceView: View {
    let onUnlock: () -> Void
    let onContinueFree: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Hero illustration
            heroIllustration
                .padding(.bottom, 48)
                .scaleEffect(appeared ? 1 : 0.85)
                .opacity(appeared ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.7), value: appeared)

            // Copy
            VStack(spacing: 12) {
                Text("Finally, shop\nwithout fear.")
                    .font(.appTitle1)
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Over 800 ingredients analyzed.\nUpdated regularly.")
                    .font(.appBody)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Spacing.xl)

            Spacer()

            // Action buttons
            VStack(spacing: 12) {
                PrimaryButton(title: "Unlock Full Scanner", action: onUnlock)

                Button(action: onContinueFree) {
                    Text("Continue for Free")
                        .font(.appSubhead)
                        .foregroundStyle(Color.textSecondary)
                        .frame(height: 44)          // Meets Apple HIG min tap target
                }
            }
            .padding(.horizontal, Spacing.containerMargin)
            .padding(.bottom, 48)
        }
        .onAppear { appeared = true }
    }

    // MARK: Hero Illustration

    private var heroIllustration: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(Color.brandLight)
                .frame(width: 180, height: 180)

            // Icon cluster
            VStack(spacing: -4) {
                Image(systemName: "cart.fill")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(Color.brandPrimary)

                // Mini badges row
                HStack(spacing: 6) {
                    miniStatus(.safe)
                    miniStatus(.caution)
                    miniStatus(.safe)
                }
            }
        }
        .frame(height: 200)
    }

    private func miniStatus(_ s: FODMAPStatus) -> some View {
        ZStack {
            Circle()
                .fill(s.backgroundColor)
                .frame(width: 28, height: 28)
            Image(systemName: s.sfSymbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(s.color)
        }
    }
}

#Preview {
    Onboarding3ConfidenceView(onUnlock: {}, onContinueFree: {})
}
