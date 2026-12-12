import SwiftUI

// MARK: - FODMAP Status
// The three-tier traffic light system based on Monash University guidelines.

enum FODMAPStatus: String, Codable, CaseIterable {
    case safe       // Green  — safe at all standard serving sizes
    case caution    // Amber  — safe only in small portions
    case avoid      // Red    — contains FODMAP triggers
    case unknown    // Grey   — not found in database

    // MARK: Display

    var label: String {
        switch self {
        case .safe:    return NSLocalizedString("status.safe",    value: "Safe",    comment: "")
        case .caution: return NSLocalizedString("status.caution", value: "Caution", comment: "")
        case .avoid:   return NSLocalizedString("status.avoid",   value: "Avoid",   comment: "")
        case .unknown: return NSLocalizedString("status.unknown", value: "Unknown", comment: "")
        }
    }

    var sublabel: String {
        switch self {
        case .safe:    return NSLocalizedString("status.sub.safe",    value: "Likely safe for IBS",        comment: "")
        case .caution: return NSLocalizedString("status.sub.caution", value: "Small portions only",        comment: "")
        case .avoid:   return NSLocalizedString("status.sub.avoid",   value: "Contains FODMAP triggers",   comment: "")
        case .unknown: return NSLocalizedString("status.sub.unknown", value: "Not in our database",        comment: "")
        }
    }

    var sfSymbol: String {
        switch self {
        case .safe:    return "checkmark.circle.fill"
        case .caution: return "exclamationmark.triangle.fill"
        case .avoid:   return "xmark.circle.fill"
        case .unknown: return "questionmark.circle.fill"
        }
    }

    // MARK: Colors

    var color: Color {
        switch self {
        case .safe:    return .statusSafe
        case .caution: return .statusCaution
        case .avoid:   return .statusAvoid
        case .unknown: return .statusUnknown
        }
    }

    var backgroundColor: Color {
        switch self {
        case .safe:    return .statusSafeBg
        case .caution: return .statusCautionBg
        case .avoid:   return .statusAvoidBg
        case .unknown: return .statusUnknownBg
        }
    }

    // MARK: Helpers

    /// Returns the worst status when comparing two results.
    /// avoid > caution > unknown > safe
    func worst(comparedTo other: FODMAPStatus) -> FODMAPStatus {
        let priority: [FODMAPStatus: Int] = [.safe: 0, .unknown: 1, .caution: 2, .avoid: 3]
        return (priority[self] ?? 0) >= (priority[other] ?? 0) ? self : other
    }

    static func fromIngredients(_ statuses: [FODMAPStatus]) -> FODMAPStatus {
        statuses.reduce(.safe) { $0.worst(comparedTo: $1) }
    }
}
