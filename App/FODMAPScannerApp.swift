import SwiftUI
import SwiftData

// MARK: - App Entry Point
//
// ─────────────────────────────────────────────────────────
// SETUP CHECKLIST (do these before first build):
//
//  1. Open Xcode → File → New → Project
//     • iOS App → Next
//     • Product Name: FODMAPScanner
//     • Bundle ID: com.nutritionscanner.fodmap
//     • Interface: SwiftUI
//     • Storage: SwiftData
//     • Save in: ~/FODMAPScanner
//
//  2. Add ALL .swift files from each subfolder to the Xcode project:
//     Drag & drop each folder (App, Models, Services, Theme,
//     Views, Resources, Legal) into the Xcode project navigator.
//     ✅ Check "Copy items if needed" → Add to target: FODMAPScanner
//
//  3. Add fodmap_database.json to Xcode:
//     Drag Resources/fodmap_database.json into project navigator.
//     In the "Add files" dialog → ✅ "Add to target: FODMAPScanner"
//
//  4. Add legal HTML files to Xcode:
//     Drag Legal/privacy-policy.html and Legal/terms-of-use.html.
//     ✅ "Add to target: FODMAPScanner"
//
//  5. Info.plist — add these keys (Xcode → FODMAPScanner target
//     → Info tab → click + to add new keys):
//
//     Key: NSCameraUsageDescription
//     Value: FODMAP Scanner uses your camera to scan food barcodes
//            and check their FODMAP safety instantly.
//
//     Key: RevenueCatAPIKey  (add when ready)
//     Value: YOUR_REVENUECAT_PUBLIC_KEY_HERE
//
//  6. Add RevenueCat via SPM (when ready to enable purchases):
//     Xcode → File → Add Package Dependencies
//     URL: https://github.com/RevenueCat/purchases-ios
//     → Up to Next Major: 5.0.0
//     → Add to target: FODMAPScanner
//     Then uncomment the RevenueCat code in SubscriptionManager.swift
// ─────────────────────────────────────────────────────────

@main
struct FODMAPScannerApp: App {
    @ObservedObject private var prefs = UserPreferences.shared

    init() {
        // Configure subscriptions (RevenueCat - see SubscriptionManager)
        SubscriptionManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if prefs.hasCompletedOnboarding {
                    ContentView()
                } else {
                    OnboardingContainerView()
                }
            }
            .preferredColorScheme(.light)   // Light mode only — no dark mode
        }
        .modelContainer(for: ScanResult.self)
    }
}
