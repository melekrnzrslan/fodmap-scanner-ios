import Foundation

// MARK: - FODMAP Category
// Based on Monash University FODMAP classifications.

enum FODMAPCategory: String, Codable {
    case fructose   // Excess fructose — apple, mango, honey
    case lactose    // Lactose — cow milk, soft cheese
    case fructans   // Fructans — wheat, onion, garlic
    case galactans  // Galacto-oligosaccharides — legumes
    case polyols    // Polyols — stone fruits, cauliflower, artificial sweeteners
    case multiple   // Contains more than one FODMAP type

    var displayName: String {
        switch self {
        case .fructose:  return "Excess Fructose"
        case .lactose:   return "Lactose"
        case .fructans:  return "Fructans"
        case .galactans:  return "GOS"
        case .polyols:   return "Polyols"
        case .multiple:  return "Multiple FODMAPs"
        }
    }
}

// MARK: - FODMAP Ingredient

struct FODMAPIngredient: Codable, Identifiable {
    let id: String                        // Unique key (lowercase English name)
    let name: String                      // Display name
    let aliases: [String]                 // Alternate names / translations
    let status: FODMAPStatus
    let category: FODMAPCategory?
    let safeServingSize: String?          // e.g. "1/4 clove" (shown to premium users)
    let note: String?                     // Extra context (shown to premium users)

    // Custom CodingKeys so JSON can omit optional fields cleanly
    enum CodingKeys: String, CodingKey {
        case id, name, aliases, status, category
        case safeServingSize = "safe_serving_size"
        case note
    }
}

// MARK: - Database Loader

struct FODMAPDatabase {
    static let shared = FODMAPDatabase()

    private(set) var ingredients: [FODMAPIngredient] = []
    private var lookup: [String: FODMAPIngredient] = [:]   // alias → ingredient

    private init() {
        guard
            let url = Bundle.main.url(forResource: "fodmap_database", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let list = try? JSONDecoder().decode([FODMAPIngredient].self, from: data)
        else {
            ingredients = []
            return
        }
        ingredients = list
        for ingredient in list {
            lookup[ingredient.id] = ingredient
            for alias in ingredient.aliases {
                lookup[alias.lowercased()] = ingredient
            }
        }
    }

    /// Returns the ingredient record for an exact or aliased name, or nil.
    /// Falls back to word-level partial matching when exact match fails.
    func find(_ name: String) -> FODMAPIngredient? {
        let cleaned = clean(name)

        // 1. Exact match
        if let hit = lookup[cleaned] { return hit }

        // 2. Word-level match: check if any alias appears as a complete word in the cleaned name
        let words = cleaned.components(separatedBy: .whitespaces)
            .map { $0.trimmingCharacters(in: .punctuationCharacters) }
            .filter { $0.count >= 2 }

        for word in words {
            if let hit = lookup[word] { return hit }
        }

        // 3. Substring match: alias (≥4 chars) is contained in the cleaned name
        for (alias, ingredient) in lookup where alias.count >= 4 {
            if cleaned.contains(alias) { return ingredient }
        }

        return nil
    }

    /// Strips percentages, underscores, and extra whitespace from raw ingredient text.
    private func clean(_ raw: String) -> String {
        var s = raw.lowercased()
        // Remove _bold_ markers (Open Food Facts uses these for allergens)
        s = s.replacingOccurrences(of: "_", with: "")
        // Remove percentage patterns like "2%", "30%", "40%"
        s = s.replacingOccurrences(of: #"\s*\d+[.,]?\d*\s*%"#,
                                    with: "",
                                    options: .regularExpression)
        // Trim
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
        return s
    }
}
