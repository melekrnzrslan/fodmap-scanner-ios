import Foundation
import SwiftData

// MARK: - ScanResult
// Persisted with SwiftData (iOS 17+). One row per barcode scan.

@Model
final class ScanResult {
    var id: UUID
    var barcode: String
    var productName: String
    var brandName: String
    var imageURL: String
    var fodmapStatus: String           // FODMAPStatus.rawValue
    var triggerIngredients: [String]   // Only the FODMAP-positive ingredients
    var allIngredients: [String]       // Full ingredient list from API
    var scannedAt: Date
    var isSaved: Bool
    var note: String

    init(
        barcode: String,
        productName: String,
        brandName: String = "",
        imageURL: String = "",
        fodmapStatus: FODMAPStatus,
        triggerIngredients: [String] = [],
        allIngredients: [String] = [],
        scannedAt: Date = .now,
        isSaved: Bool = false,
        note: String = ""
    ) {
        self.id                  = UUID()
        self.barcode             = barcode
        self.productName         = productName
        self.brandName           = brandName
        self.imageURL            = imageURL
        self.fodmapStatus        = fodmapStatus.rawValue
        self.triggerIngredients  = triggerIngredients
        self.allIngredients      = allIngredients
        self.scannedAt           = scannedAt
        self.isSaved             = isSaved
        self.note                = note
    }

    // MARK: Computed

    var statusEnum: FODMAPStatus {
        FODMAPStatus(rawValue: fodmapStatus) ?? .unknown
    }

    var displayBrand: String {
        brandName.isEmpty ? "Unknown Brand" : brandName
    }

    var relativeDate: String {
        let cal = Calendar.current
        if cal.isDateInToday(scannedAt) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return "Today, \(formatter.string(from: scannedAt))"
        } else if cal.isDateInYesterday(scannedAt) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return "Yesterday, \(formatter.string(from: scannedAt))"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d, h:mm a"
            return formatter.string(from: scannedAt)
        }
    }
}
