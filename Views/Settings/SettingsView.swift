import SwiftUI

// MARK: - Settings View (Tab 4)

struct SettingsView: View {
    @ObservedObject private var prefs         = UserPreferences.shared
    @StateObject  private var subscriptions   = SubscriptionManager.shared

    @State private var showPaywall      = false
    @State private var showWebView: WebType? = nil
    @State private var showRestoreAlert = false
    @State private var restoreMessage   = ""

    enum WebType: Identifiable {
        case privacy, terms
        var id: Self { self }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                List {
                    // Premium Section
                    Section { premiumRow }

                    // Diet Section
                    Section("Diet Settings") {
                        Toggle(isOn: $prefs.strictMode) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Strict Mode")
                                    .font(.appBody)
                                Text("Treat Caution items as Avoid")
                                    .font(.appCaption)
                                    .foregroundStyle(Color.textSecondary)
                            }
                        }
                        .tint(Color.brandPrimary)
                    }

                    // About
                    Section("About This App") { disclaimerRow }

                    // Legal
                    Section("Legal") {
                        Button(action: { showWebView = .privacy }) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(Color.textPrimary)
                        }
                        Button(action: { showWebView = .terms }) {
                            Label("Terms of Use", systemImage: "doc.text.fill")
                                .foregroundStyle(Color.textPrimary)
                        }
                        Button(action: restorePurchases) {
                            Label("Restore Purchases", systemImage: "arrow.counterclockwise")
                                .foregroundStyle(Color.textPrimary)
                        }
                    }

                    // App Info
                    Section {
                        HStack {
                            Text("Version").foregroundStyle(Color.textPrimary)
                            Spacer()
                            Text(appVersion).foregroundStyle(Color.textTertiary)
                        }
                        HStack {
                            Text("FODMAP Data").foregroundStyle(Color.textPrimary)
                            Spacer()
                            Text("Monash University")
                                .font(.appCaption)
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $showWebView) { type in
            NavigationStack {
                WebContentView(htmlFileName: type == .privacy ? "privacy-policy" : "terms-of-use")
                    .navigationTitle(type == .privacy ? "Privacy Policy" : "Terms of Use")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Done") { showWebView = nil }
                        }
                    }
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(onDismiss: { showPaywall = false })
        }
        .alert("Purchases Restored", isPresented: $showRestoreAlert) {
            Button("OK") {}
        } message: {
            Text(restoreMessage)
        }
    }

    // MARK: Premium Row

    @ViewBuilder
    private var premiumRow: some View {
        if KeychainManager.shared.isPremium {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundStyle(Color.premiumGold)
                Text("Premium Active")
                    .font(.appBody)
                    .foregroundStyle(Color.textPrimary)
                Spacer()
                Text("✓").foregroundStyle(Color.statusSafe)
            }
        } else {
            Button(action: { showPaywall = true }) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundStyle(Color.premiumGold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Upgrade to Premium")
                            .font(.appBody)
                            .foregroundStyle(Color.textPrimary)
                        Text("Unlimited scans + full analysis")
                            .font(.appCaption)
                            .foregroundStyle(Color.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.textTertiary)
                }
            }
        }
    }

    // MARK: Disclaimer Row

    private var disclaimerRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Medical Disclaimer")
                .font(.appSubhead)
                .foregroundStyle(Color.textPrimary)
            Text("This app is for informational purposes only and does not constitute medical advice. Always consult a registered dietitian or healthcare provider for personalized dietary guidance. FODMAP data is based on Monash University research.")
                .font(.appCaption)
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }

    // MARK: Helpers

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private func restorePurchases() {
        Task {
            await subscriptions.restorePurchases()
            restoreMessage = subscriptions.errorMessage ?? "Purchases restored successfully."
            showRestoreAlert = true
        }
    }
}

#Preview { SettingsView() }
