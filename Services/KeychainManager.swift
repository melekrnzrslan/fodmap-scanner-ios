import Foundation
import Security

// MARK: - KeychainManager
// Stores premium status in Keychain so it can't be bypassed via UserDefaults editing.

final class KeychainManager {
    static let shared = KeychainManager()
    private init() {}

    private let service = "com.nutritionscanner.fodmap"
    private let premiumKey = "isPremium"

    // MARK: Public API

    var isPremium: Bool {
        get { readBool(key: premiumKey) ?? false }
        set { writeBool(key: premiumKey, value: newValue) }
    }

    // MARK: Private Helpers

    private func writeBool(key: String, value: Bool) {
        let data = Data([value ? 1 : 0])
        let query: [String: Any] = [
            kSecClass as String:            kSecClassGenericPassword,
            kSecAttrService as String:      service,
            kSecAttrAccount as String:      key,
            kSecValueData as String:        data
        ]
        SecItemDelete(query as CFDictionary)    // always delete first
        SecItemAdd(query as CFDictionary, nil)
    }

    private func readBool(key: String) -> Bool? {
        let query: [String: Any] = [
            kSecClass as String:            kSecClassGenericPassword,
            kSecAttrService as String:      service,
            kSecAttrAccount as String:      key,
            kSecReturnData as String:       true,
            kSecMatchLimit as String:       kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let byte = data.first else { return nil }
        return byte == 1
    }

    func clearAll() {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        SecItemDelete(query as CFDictionary)
    }
}
