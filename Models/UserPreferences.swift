import Foundation
import Combine

// MARK: - UserPreferences
// Light wrapper around UserDefaults. Publishes changes for SwiftUI reactivity.

final class UserPreferences: ObservableObject {
    static let shared = UserPreferences()

    private let defaults = UserDefaults.standard

    // MARK: Keys
    private enum Key {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let hasSeenPaywall         = "hasSeenPaywall"
        static let strictMode             = "strictMode"
        static let dailyReminderEnabled   = "dailyReminderEnabled"
        static let reminderTime           = "reminderTime"
        static let dailyScanCount         = "dailyScanCount"
        static let dailyScanDate          = "dailyScanDate"
    }

    // MARK: Onboarding
    @Published var hasCompletedOnboarding: Bool {
        didSet { defaults.set(hasCompletedOnboarding, forKey: Key.hasCompletedOnboarding) }
    }

    @Published var hasSeenPaywall: Bool {
        didSet { defaults.set(hasSeenPaywall, forKey: Key.hasSeenPaywall) }
    }

    // MARK: Diet Preferences
    @Published var strictMode: Bool {
        didSet { defaults.set(strictMode, forKey: Key.strictMode) }
    }

    @Published var dailyReminderEnabled: Bool {
        didSet { defaults.set(dailyReminderEnabled, forKey: Key.dailyReminderEnabled) }
    }

    // MARK: Free Tier Limits
    // Free users: 3 scans/day
    private let freeDailyLimit = 3

    var remainingFreeScans: Int {
        refreshDailyCountIfNeeded()
        let used = defaults.integer(forKey: Key.dailyScanCount)
        return max(0, freeDailyLimit - used)
    }

    func recordScan() {
        refreshDailyCountIfNeeded()
        let count = defaults.integer(forKey: Key.dailyScanCount)
        defaults.set(count + 1, forKey: Key.dailyScanCount)
    }

    func canScan(isPremium: Bool) -> Bool {
        if isPremium { return true }
        return remainingFreeScans > 0
    }

    private func refreshDailyCountIfNeeded() {
        let stored = defaults.object(forKey: Key.dailyScanDate) as? Date ?? Date.distantPast
        if !Calendar.current.isDateInToday(stored) {
            defaults.set(0, forKey: Key.dailyScanCount)
            defaults.set(Date(), forKey: Key.dailyScanDate)
        }
    }

    // MARK: Init
    private init() {
        hasCompletedOnboarding = defaults.bool(forKey: Key.hasCompletedOnboarding)
        hasSeenPaywall         = defaults.bool(forKey: Key.hasSeenPaywall)
        strictMode             = defaults.bool(forKey: Key.strictMode)
        dailyReminderEnabled   = defaults.bool(forKey: Key.dailyReminderEnabled)
    }
}
