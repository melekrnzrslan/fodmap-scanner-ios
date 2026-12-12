import Foundation

// MARK: - Analysis Result

struct AnalysisResult {
    let overallStatus: FODMAPStatus
    let triggersFound: [TriggerMatch]
    let allAnalyzed: [IngredientAnalysis]
}

struct TriggerMatch {
    let ingredientName: String      // As found in the product
    let matchedRecord: FODMAPIngredient
}

struct IngredientAnalysis {
    let rawName: String
    let status: FODMAPStatus
    let category: FODMAPCategory?
    let matchedRecord: FODMAPIngredient?
}

// MARK: - FODMAPAnalyzer

final class FODMAPAnalyzer {
    static let shared = FODMAPAnalyzer()
    private init() {}

    private let db = FODMAPDatabase.shared

    // MARK: Analyze

    func analyze(
        ingredients: [String],
        strictMode: Bool = false
    ) -> AnalysisResult {
        var allAnalyzed: [IngredientAnalysis] = []
        var triggers: [TriggerMatch] = []

        for raw in ingredients {
            let match = db.find(raw)
            var effectiveStatus = match?.status ?? .unknown

            // Strict mode: treat caution as avoid
            if strictMode && effectiveStatus == .caution {
                effectiveStatus = .avoid
            }

            let analysis = IngredientAnalysis(
                rawName: raw,
                status: effectiveStatus,
                category: match?.category,
                matchedRecord: match
            )
            allAnalyzed.append(analysis)

            if effectiveStatus == .avoid || effectiveStatus == .caution {
                if let record = match {
                    triggers.append(TriggerMatch(ingredientName: raw, matchedRecord: record))
                }
            }
        }

        let statuses = allAnalyzed.map { $0.status }
        let overall  = FODMAPStatus.fromIngredients(statuses.isEmpty ? [.unknown] : statuses)

        return AnalysisResult(
            overallStatus: overall,
            triggersFound: triggers,
            allAnalyzed: allAnalyzed
        )
    }

    // MARK: Analyze Parsed Product

    func analyze(
        product: ParsedProduct,
        strictMode: Bool = false
    ) -> AnalysisResult {
        analyze(ingredients: product.ingredientsList, strictMode: strictMode)
    }
}
