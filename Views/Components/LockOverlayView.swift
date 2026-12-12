import SwiftUI

// MARK: - Lock Overlay View
// Frosted-glass premium gate. Tapping triggers a haptic + opens Paywall.

struct LockOverlayView: View {
    var title: String = "Premium Feature"
    var subtitle: String = "Upgrade to unlock full details."
    var onUpgrade: () -> Void

    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onUpgrade()
        }) {
            VStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.textSecondary)

                Text(title)
                    .font(.appHeadline)
                    .foregroundStyle(Color.textPrimary)

                Text(subtitle)
                    .font(.appCaption)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)

                Text("Upgrade")
                    .font(.appLabelCaps)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .background(Color.brandPrimary)
                    .clipShape(Capsule())
                    .padding(.top, 4)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            .regularMaterial,   // iOS native blur
            in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .strokeBorder(Color.separator, lineWidth: 0.5)
        )
    }
}

// MARK: - Premium Gate Row
// Single blurred row indicating locked content.

struct LockedRow: View {
    var onUpgrade: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "lock.fill")
                .font(.system(size: 13))
                .foregroundStyle(Color.textTertiary)

            Text("Unlock full details")
                .font(.appSubhead)
                .foregroundStyle(Color.textSecondary)

            Spacer()

            Button("Upgrade", action: onUpgrade)
                .font(.appCaption)
                .foregroundStyle(Color.brandPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.brandLight)
                .clipShape(Capsule())
        }
        .frame(minHeight: 44)
    }
}

#Preview {
    VStack(spacing: 24) {
        LockOverlayView(
            title: "Serving Size Guide",
            subtitle: "Get Monash-certified serving thresholds with Premium.",
            onUpgrade: {}
        )

        LockedRow(onUpgrade: {})
    }
    .padding()
    .background(Color.appBackground)
}
