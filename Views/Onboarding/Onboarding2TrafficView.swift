import SwiftUI

// MARK: - Onboarding Screen 2: "IBS triggers, decoded."
// Shows three traffic-light badges side by side with explanations.

struct Onboarding2TrafficView: View {
    let onNext: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Badges
            HStack(spacing: 20) {
                ForEach(Array(badges.enumerated()), id: \.offset) { i, badge in
                    badgeItem(badge, delay: Double(i) * 0.12)
                }
            }
            .padding(.bottom, 48)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
            .animation(.spring(response: 0.5).delay(0.1), value: appeared)

            // Copy
            VStack(spacing: 12) {
                Text("IBS triggers, decoded.")
                    .font(.appTitle1)
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Based on Monash University\nFODMAP guidelines.")
                    .font(.appBody)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Spacing.xl)

            Spacer()

            PrimaryButton(title: "Next →", action: onNext)
                .padding(.horizontal, Spacing.containerMargin)
                .padding(.bottom, 48)
        }
        .onAppear { appeared = true }
    }

    // MARK: Badge Row Data

    private let badges: [(status: FODMAPStatus, desc: String)] = [
        (.safe,    "Safe to eat"),
        (.caution, "Small portions"),
        (.avoid,   "Avoid this")
    ]

    @ViewBuilder
    private func badgeItem(_ item: (status: FODMAPStatus, desc: String), delay: Double) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(item.status.backgroundColor)
                    .frame(width: 72, height: 72)
                    .shadow(
                        color: item.status.color.opacity(0.25),
                        radius: 10, x: 0, y: 4
                    )

                Image(systemName: item.status.sfSymbol)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(item.status.color)
            }

            Text(item.status.label)
                .font(.appLabelCaps)
                .foregroundStyle(item.status.color)

            Text(item.desc)
                .font(.appCaption)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    Onboarding2TrafficView(onNext: {})
}
