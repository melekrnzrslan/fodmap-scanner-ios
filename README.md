# FODMAP Scanner: IBS Diet App

[![App Store](https://img.shields.io/badge/App%20Store-live-0D96F6?logo=apple)](https://apps.apple.com/app/id6770449920) ![iOS 17+](https://img.shields.io/badge/iOS-17%2B-black) ![SwiftUI](https://img.shields.io/badge/SwiftUI-orange) ![RevenueCat](https://img.shields.io/badge/RevenueCat-subscriptions-F25A5A)

Scan a barcode and see in a traffic-light view (safe / caution / avoid) whether a food fits a low-FODMAP diet for IBS.


Built and run end to end by **Melek Kurnazarslan**: product idea, specs, design direction, AI-assisted development (Claude Code), App Store submission, pricing, ASO and localization.

## Product decisions

- Built for a niche with a real need: people on a low-FODMAP diet who read every label. Existing apps were dated or hard to use.
- Onboarding (3 steps) → paywall right after onboarding with a "Continue for free" option, as App Store guideline 5.1.1(v) requires.
- Result screen explains which ingredient is the trigger, not only the verdict.
- Scan history and saved foods are premium; scanning stays free to keep the core value open.
- Medical disclaimer flow to pass App Review for a health app. Shipped in 12 languages.

## Tech

- SwiftUI, SwiftData
- AVFoundation barcode scanner, local FODMAP ingredient database (JSON)
- RevenueCat subscriptions, Keychain premium state
- WKWebView for in-app privacy policy and terms
- XcodeGen project

## Run

Open the `.xcodeproj` in Xcode 16+ (or run `xcodegen` first if the project uses `project.yml`), pick an iOS 17+ simulator and run.

> **Note:** this is a public showcase copy of a live app. The RevenueCat public SDK key is replaced with `appl_YOUR_REVENUECAT_PUBLIC_KEY`; add your own to run purchases. Internal notes and store-upload tooling with account details are left out.
