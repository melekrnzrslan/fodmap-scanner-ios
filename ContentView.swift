import SwiftUI

// MARK: - Content View
// Root TabView. 4 tabs: Scanner / History / Saved / Settings.
// Design: white tab bar, 83pt height, Sage Green active icons.

struct ContentView: View {
    @StateObject private var prefs         = UserPreferences.shared
    @StateObject private var subscriptions = SubscriptionManager.shared
    @State private var selectedTab: Int    = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ScannerView()
                .tabItem {
                    Label("Scanner", systemImage: selectedTab == 0
                          ? "barcode.viewfinder"
                          : "barcode.viewfinder")
                }
                .tag(0)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: selectedTab == 1
                          ? "clock.arrow.circlepath"
                          : "clock.arrow.circlepath")
                }
                .tag(1)

            SavedView()
                .tabItem {
                    Label("Saved", systemImage: selectedTab == 2
                          ? "bookmark.fill"
                          : "bookmark")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: selectedTab == 3
                          ? "gearshape.fill"
                          : "gearshape")
                }
                .tag(3)
        }
        .tint(.brandPrimary)
        .preferredColorScheme(.light)       // Light only — no dark mode
        .onAppear {
            configureTabBarAppearance()
            Task { await subscriptions.refreshStatus() }
        }
    }

    // MARK: Tab Bar Appearance

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white

        // Separator line
        appearance.shadowImage = UIImage()
        appearance.shadowColor = UIColor(Color.separator)

        // Active item
        let activeAttr: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(Color.brandPrimary)
        ]
        // Inactive item
        let inactiveAttr: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(Color.textTertiary)
        ]

        appearance.stackedLayoutAppearance.selected.iconColor       = UIColor(Color.brandPrimary)
        appearance.stackedLayoutAppearance.normal.iconColor         = UIColor(Color.textTertiary)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes  = activeAttr
        appearance.stackedLayoutAppearance.normal.titleTextAttributes    = inactiveAttr

        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
}
