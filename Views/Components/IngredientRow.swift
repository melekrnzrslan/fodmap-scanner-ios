import SwiftUI

// MARK: - Ingredient Row
// Used in ResultView's ingredient list. 48pt min height, separator, status dot.

struct IngredientRow: View {
    let analysis: IngredientAnalysis
    var isPremium: Bool = false
    var index: Int = 0           // For stagger animation

    @State private var appeared = false

    var body: some View {
        HStack(spacing: 12) {
            // Status dot
            StatusDot(status: analysis.status)

            // Name + category
            VStack(alignment: .leading, spacing: 2) {
                Text(analysis.rawName.capitalized)
                    .font(.appBody)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)

                if let cat = analysis.category {
                    Text(cat.displayName)
                        .font(.appCaption)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer()

            // Right: premium lock or status label
            if analysis.status == .avoid || analysis.status == .caution {
                if isPremium {
                    Text(analysis.status.label)
                        .font(.appLabelCaps)
                        .foregroundStyle(analysis.status.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(analysis.status.backgroundColor)
                        .clipShape(Capsule())
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.textTertiary)
                }
            }
        }
        .frame(minHeight: 48)
        .offset(y: appeared ? 0 : 12)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(
                .easeOut(duration: 0.3)
                .delay(Double(index) * 0.04)
            ) {
                appeared = true
            }
        }
    }
}

// MARK: - Simple Trigger Row (for trigger list at top of ResultView)

struct TriggerChip: View {
    let name: String
    let status: FODMAPStatus

    var body: some View {
        Text(name.capitalized)
            .font(.appCaption)
            .foregroundStyle(status.color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(status.backgroundColor)
            .clipShape(Capsule())
    }
}

#Preview {
    List {
        IngredientRow(
            analysis: IngredientAnalysis(
                rawName: "garlic",
                status: .avoid,
                category: .fructans,
                matchedRecord: nil
            ),
            isPremium: false,
            index: 0
        )
        IngredientRow(
            analysis: IngredientAnalysis(
                rawName: "honey",
                status: .caution,
                category: .fructose,
                matchedRecord: nil
            ),
            isPremium: true,
            index: 1
        )
        IngredientRow(
            analysis: IngredientAnalysis(
                rawName: "water",
                status: .safe,
                category: nil,
                matchedRecord: nil
            ),
            isPremium: false,
            index: 2
        )
    }
    .listStyle(.plain)
}
