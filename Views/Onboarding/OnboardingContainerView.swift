import SwiftUI

// MARK: - Onboarding Container
// Controls navigation between the 3 onboarding pages → Paywall.

struct OnboardingContainerView: View {
    @ObservedObject private var prefs = UserPreferences.shared
    @State private var currentPage: Int = 0
    @State private var showPaywall: Bool = false

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            TabView(selection: $currentPage) {
                Onboarding1ScannerView(onNext: nextPage)
                    .tag(0)
                Onboarding2TrafficView(onNext: nextPage)
                    .tag(1)
                Onboarding3ConfidenceView(
                    onUnlock: { showPaywall = true },
                    onContinueFree: completeFree
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)

            // Page dots
            VStack {
                Spacer()
                PageDots(total: 3, current: currentPage)
                    .padding(.bottom, 140)
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(onDismiss: completeFree)
        }
    }

    private func nextPage() {
        withAnimation { currentPage = min(currentPage + 1, 2) }
    }

    private func completeFree() {
        prefs.hasCompletedOnboarding = true
    }
}

// MARK: - Page Indicator Dots

private struct PageDots: View {
    let total: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i == current ? Color.brandPrimary : Color.outlineVariant)
                    .frame(width: i == current ? 20 : 6, height: 6)
                    .animation(.spring(response: 0.3), value: current)
            }
        }
    }
}

#Preview {
    OnboardingContainerView()
}
