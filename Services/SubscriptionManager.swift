import Foundation
import RevenueCat

// MARK: - Subscription Manager
// RevenueCat wrapper — all purchase logic lives here.
// isPremium is mirrored to Keychain after every status check.

@MainActor
final class SubscriptionManager: ObservableObject {

    static let shared = SubscriptionManager()

    // MARK: Published State

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var plans: [Plan] = []

    // MARK: Plan Model

    struct Plan: Identifiable {
        let id: String          // RevenueCat package identifier
        let title: String
        let price: String
        let period: String
        let pricePerMonth: String
        let isBestValue: Bool
    }

    // MARK: Init

    private init() {}

    // MARK: Configure (call once at app launch)

    func configure() {
        let apiKey = Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String ?? ""
        Purchases.configure(withAPIKey: apiKey)
        Purchases.logLevel = .warn

        Task { await refreshStatus() }
    }

    // MARK: Refresh Premium Status

    func refreshStatus() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            let active = info.entitlements["premium"]?.isActive == true
            KeychainManager.shared.isPremium = active
            await loadOffering()
        } catch {
            // Silently fail — use cached Keychain value
        }
    }

    // MARK: Load Offering

    private func loadOffering() async {
        do {
            let offerings = try await Purchases.shared.offerings()
            print("📦 [Offering] Current: \(offerings.current?.identifier ?? "nil")")
            guard let current = offerings.current else {
                print("📦 [Offering] No current offering found!")
                return
            }

            print("📦 [Offering] Packages count: \(current.availablePackages.count)")
            for pkg in current.availablePackages {
                print("📦 [Offering] Package: \(pkg.identifier) | type: \(pkg.packageType) | productID: \(pkg.storeProduct.productIdentifier) | price: \(pkg.storeProduct.localizedPriceString)")
            }

            plans = current.availablePackages.compactMap { package in
                makePlan(from: package)
            }
            print("📦 [Offering] Plans built: \(plans.map { $0.title })")
        } catch {
            print("📦 [Offering] ERROR: \(error)")
        }
    }

    private func makePlan(from package: Package) -> Plan? {
        let product = package.storeProduct
        let price = product.localizedPriceString
        let id = product.productIdentifier

        switch package.packageType {
        case .annual:
            let monthly = product.pricePerMonth.map { formatPrice($0) } ?? ""
            return Plan(id: id, title: "Yearly", price: price,
                        period: "per year", pricePerMonth: "\(monthly)/mo", isBestValue: true)
        case .monthly:
            return Plan(id: id, title: "Monthly", price: price,
                        period: "per month", pricePerMonth: "", isBestValue: false)
        case .weekly:
            return Plan(id: id, title: "Weekly", price: price,
                        period: "per week", pricePerMonth: "", isBestValue: false)
        default:
            return nil
        }
    }

    private func formatPrice(_ decimal: NSDecimalNumber) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: decimal) ?? "\(decimal)"
    }

    // MARK: Purchase

    func purchase(planID: String) async {
        isLoading = true
        defer { isLoading = false }

        do {
            print("🛒 [Purchase] Starting for planID: \(planID)")
            let offerings = try await Purchases.shared.offerings()
            print("🛒 [Purchase] Offerings loaded. Current: \(offerings.current?.identifier ?? "nil")")
            print("🛒 [Purchase] Available packages: \(offerings.current?.availablePackages.map { $0.storeProduct.productIdentifier } ?? [])")

            guard let package = offerings.current?.availablePackages.first(where: {
                $0.storeProduct.productIdentifier == planID
            }) else {
                print("🛒 [Purchase] ERROR: Package not found for \(planID)")
                errorMessage = "Product not found. Please try again."
                return
            }

            print("🛒 [Purchase] Found package: \(package.identifier). Calling purchase...")
            let result = try await Purchases.shared.purchase(package: package)
            print("🛒 [Purchase] Result received. userCancelled: \(result.userCancelled)")
            let active = result.customerInfo.entitlements["premium"]?.isActive == true
            print("🛒 [Purchase] Premium active: \(active)")
            KeychainManager.shared.isPremium = active

            if !active {
                errorMessage = "Purchase completed but premium access not activated. Please restore purchases."
            }
        } catch let error as ErrorCode {
            print("🛒 [Purchase] ErrorCode: \(error) — \(error.localizedDescription)")
            if error == .purchaseCancelledError { return }
            errorMessage = error.localizedDescription
        } catch {
            print("🛒 [Purchase] Unknown error: \(error)")
            errorMessage = error.localizedDescription
        }
    }

    // MARK: Restore Purchases

    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let info = try await Purchases.shared.restorePurchases()
            let active = info.entitlements["premium"]?.isActive == true
            KeychainManager.shared.isPremium = active

            if !active {
                errorMessage = "No active subscription found for this Apple ID."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
