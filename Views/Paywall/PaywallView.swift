import SwiftUI

// MARK: - Paywall View
// Apple Guideline 5.1.1v compliant:
//  ✅ Continue for Free (visible, not hidden)
//  ✅ Cancel anytime text
//  ✅ Restore Purchases
//  ✅ Privacy Policy + Terms links
//  ✅ Price and duration clearly visible

struct PaywallView: View {
    let onDismiss: () -> Void

    @StateObject private var subscriptions = SubscriptionManager.shared
    @State private var selectedPlanID: String = "com.nutritionscanner.fodmap.yearly"
    @State private var showWebView: WebViewType? = nil
    @Environment(\.dismiss) private var dismiss

    enum WebViewType: Identifiable {
        case privacy, terms
        var id: Self { self }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header
                    featureList
                    planPicker
                    actionSection
                    legalFooter
                        .padding(.bottom, 40)
                }
            }
        }
        .sheet(item: $showWebView) { type in
            LegalWebView(type: type)
        }
        .alert("Error", isPresented: Binding(
            get: { subscriptions.errorMessage != nil },
            set: { if !$0 { subscriptions.errorMessage = nil } }
        )) {
            Button("OK") { subscriptions.errorMessage = nil }
        } message: {
            Text(subscriptions.errorMessage ?? "")
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button(action: {
                    UserPreferences.shared.hasSeenPaywall = true
                    onDismiss()
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.textSecondary)
                        .frame(width: 30, height: 30)
                        .background(Color.surfaceCard)
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, Spacing.containerMargin)
            .padding(.top, 16)

            // Hero icon
            ZStack {
                Circle()
                    .fill(Color.brandLight)
                    .frame(width: 80, height: 80)
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(Color.brandPrimary)
            }
            .padding(.top, 8)

            Text("Unlock FODMAP Scanner")
                .font(.appTitle2)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)

            Text("Scan unlimited foods. Never guess again.")
                .font(.appSubhead)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Spacing.containerMargin)
        .padding(.bottom, Spacing.lg)
    }

    // MARK: Feature List

    private var featureList: some View {
        VStack(spacing: 12) {
            FeatureRow(icon: "infinity", text: "Unlimited scans")
            FeatureRow(icon: "list.bullet.clipboard", text: "Full ingredient analysis")
            FeatureRow(icon: "bookmark.fill", text: "Save unlimited foods")
            FeatureRow(icon: "chart.bar.fill", text: "Serving size guidance")
        }
        .padding(.horizontal, Spacing.containerMargin)
        .padding(.bottom, Spacing.lg)
    }

    // MARK: Plan Picker

    private var planPicker: some View {
        VStack(spacing: 10) {
            ForEach(subscriptions.plans) { plan in
                PlanCard(
                    plan: plan,
                    isSelected: plan.id == selectedPlanID
                ) {
                    withAnimation(.spring(response: 0.25)) {
                        selectedPlanID = plan.id
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.containerMargin)
        .padding(.bottom, Spacing.lg)
    }

    // MARK: Action Section

    private var actionSection: some View {
        VStack(spacing: 12) {
            PrimaryButton(
                title: "Start Free Trial",
                isLoading: subscriptions.isLoading
            ) {
                Task { await subscriptions.purchase(planID: selectedPlanID) }
            }

            Text("Cancel anytime. Billed through App Store.")
                .font(.appCaption)
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)

            Button(action: {
                UserPreferences.shared.hasSeenPaywall = true
                onDismiss()
            }) {
                Text("Continue for Free")
                    .font(.appSubhead)
                    .foregroundStyle(Color.textSecondary)
                    .frame(height: 44)
            }
        }
        .padding(.horizontal, Spacing.containerMargin)
        .padding(.bottom, Spacing.md)
    }

    // MARK: Legal Footer

    private var legalFooter: some View {
        HStack(spacing: 16) {
            Button("Restore Purchases") {
                Task { await subscriptions.restorePurchases() }
            }
            .font(.appCaption)
            .foregroundStyle(Color.textSecondary)

            Divider().frame(height: 14)

            Button("Privacy") { showWebView = .privacy }
                .font(.appCaption)
                .foregroundStyle(Color.textSecondary)

            Divider().frame(height: 14)

            Button("Terms") { showWebView = .terms }
                .font(.appCaption)
                .foregroundStyle(Color.textSecondary)
        }
    }
}

// MARK: - Feature Row

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.brandPrimary)
                .frame(width: 28, height: 28)
                .background(Color.brandLight)
                .clipShape(Circle())

            Text(text)
                .font(.appBody)
                .foregroundStyle(Color.textPrimary)

            Spacer()
        }
    }
}

// MARK: - Plan Card

private struct PlanCard: View {
    let plan: SubscriptionManager.Plan
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    if plan.isBestValue {
                        Text("BEST VALUE")
                            .font(.appLabelCaps)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.brandPrimary)
                            .clipShape(Capsule())
                    }

                    Text(plan.title)
                        .font(.appHeadline)
                        .foregroundStyle(Color.textPrimary)

                    if !plan.pricePerMonth.isEmpty {
                        Text(plan.pricePerMonth)
                            .font(.appCaption)
                            .foregroundStyle(Color.textSecondary)
                    }
                }

                Spacer()

                Text(plan.price)
                    .font(.appSubhead)
                    .foregroundStyle(isSelected ? Color.brandPrimary : Color.textSecondary)
            }
            .padding(Spacing.md)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .strokeBorder(
                        isSelected ? Color.brandPrimary : Color.outlineVariant,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Legal Web View

struct LegalWebView: View {
    let type: PaywallView.WebViewType
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            WebContentView(htmlFileName: type == .privacy ? "privacy-policy" : "terms-of-use")
                .navigationTitle(type == .privacy ? "Privacy Policy" : "Terms of Use")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
        }
    }
}

// MARK: - WebContent (WKWebView wrapper)

import WebKit

struct WebContentView: UIViewRepresentable {
    let htmlFileName: String

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView()
        if let url = Bundle.main.url(forResource: htmlFileName, withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

#Preview {
    PaywallView(onDismiss: {})
}
