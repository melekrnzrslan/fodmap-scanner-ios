import SwiftUI

// MARK: - Result View
// Shows FODMAP verdict after a barcode scan.
// Design: badge first, triggers, full ingredient list, locked serving section.

struct ResultView: View {
    let result: ScanResult
    let onScanAnother: () -> Void

    @StateObject private var subscriptions = SubscriptionManager.shared
    @State private var showPaywall: Bool = false
    @State private var savedFeedback: Bool = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    navigationBar
                    statusHeader
                    if !result.triggerIngredients.isEmpty {
                        triggerSection
                    }
                    ingredientSection
                    servingSection
                    Spacer(minLength: 100)
                }
            }

            // Bottom CTA
            bottomBar
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(onDismiss: { showPaywall = false })
        }
        .preferredColorScheme(.light)
    }

    // MARK: Navigation Bar

    private var navigationBar: some View {
        HStack {
            Button(action: onScanAnother) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Back")
                        .font(.appSubhead)
                }
                .foregroundStyle(Color.brandPrimary)
            }
            Spacer()
            Text("Scan Result")
                .font(.appHeadline)
                .foregroundStyle(Color.textPrimary)
            Spacer()
            // Save button
            Button(action: toggleSave) {
                Image(systemName: result.isSaved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 18))
                    .foregroundStyle(result.isSaved ? Color.brandPrimary : Color.textSecondary)
                    .scaleEffect(savedFeedback ? 1.3 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: savedFeedback)
            }
            .frame(width: 44, height: 44)
        }
        .padding(.horizontal, Spacing.containerMargin)
        .padding(.vertical, Spacing.md)
    }

    // MARK: Status Header

    private var statusHeader: some View {
        VStack(spacing: 20) {
            // Large FODMAP badge
            FODMAPBadge(status: result.statusEnum)

            // Product info
            VStack(spacing: 4) {
                Text(result.productName)
                    .font(.appTitle2)
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)

                Text(result.displayBrand)
                    .font(.appCaption)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .padding(.horizontal, Spacing.containerMargin)
        .padding(.vertical, Spacing.lg)
    }

    // MARK: Trigger Section (FODMAP triggers found)

    private var triggerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FODMAP Triggers Found")
                .font(.appLabelCaps)
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, Spacing.containerMargin)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(result.triggerIngredients, id: \.self) { name in
                        TriggerChip(name: name, status: result.statusEnum)
                    }
                }
                .padding(.horizontal, Spacing.containerMargin)
            }
        }
        .padding(.bottom, Spacing.lg)
    }

    // MARK: Ingredient Section

    private var ingredientSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Ingredients Analyzed")
                .font(.appLabelCaps)
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, Spacing.containerMargin)
                .padding(.bottom, Spacing.sm)

            VStack(spacing: 0) {
                ForEach(Array(analyzedIngredients.prefix(15).enumerated()), id: \.offset) { i, analysis in
                    IngredientRow(
                        analysis: analysis,
                        isPremium: KeychainManager.shared.isPremium,
                        index: i
                    )
                    .padding(.horizontal, Spacing.containerMargin)

                    if i < min(analyzedIngredients.count - 1, 14) {
                        Divider()
                            .padding(.leading, Spacing.containerMargin + 20)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
            .padding(.horizontal, Spacing.containerMargin)
        }
        .padding(.bottom, Spacing.lg)
    }

    // MARK: Serving Size Section (Premium locked)

    private var servingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Serving Size Guide")
                .font(.appLabelCaps)
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, Spacing.containerMargin)

            if KeychainManager.shared.isPremium {
                // Premium: show serving info
                VStack(spacing: 0) {
                    ForEach(result.triggerIngredients.prefix(3), id: \.self) { name in
                        HStack {
                            Text(name.capitalized)
                                .font(.appBody)
                                .foregroundStyle(Color.textPrimary)
                            Spacer()
                            if let ingredient = FODMAPDatabase.shared.find(name),
                               let serving = ingredient.safeServingSize {
                                Text(serving)
                                    .font(.appSubhead)
                                    .foregroundStyle(Color.statusSafe)
                            } else {
                                Text("Avoid")
                                    .font(.appSubhead)
                                    .foregroundStyle(Color.statusAvoid)
                            }
                        }
                        .frame(minHeight: 44)
                        .padding(.horizontal, Spacing.containerMargin)
                        Divider().padding(.leading, Spacing.containerMargin)
                    }
                }
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
                .padding(.horizontal, Spacing.containerMargin)
            } else {
                LockOverlayView(
                    title: "Unlock Portions",
                    subtitle: "Get Monash-certified serving sizes with Premium.",
                    onUpgrade: { showPaywall = true }
                )
                .padding(.horizontal, Spacing.containerMargin)
            }
        }
        .padding(.bottom, Spacing.lg)
    }

    // MARK: Bottom Bar

    private var bottomBar: some View {
        VStack(spacing: 0) {
            Divider()
            Button(action: onScanAnother) {
                HStack(spacing: 8) {
                    Image(systemName: "barcode.viewfinder")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Scan Another")
                        .font(.appHeadline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.brandPrimary)
                .clipShape(Capsule())
                .shadow(
                    color: Color.brandPrimary.opacity(0.30),
                    radius: 12, x: 0, y: 4
                )
            }
            .padding(.horizontal, Spacing.containerMargin)
            .padding(.vertical, Spacing.md)
            .background(Color.white)
        }
    }

    // MARK: Helpers

    private var analyzedIngredients: [IngredientAnalysis] {
        if result.allIngredients.isEmpty { return [] }
        return result.allIngredients.map { name in
            let match = FODMAPDatabase.shared.find(name)
            return IngredientAnalysis(
                rawName: name,
                status: match?.status ?? .unknown,
                category: match?.category,
                matchedRecord: match
            )
        }
    }

    private func toggleSave() {
        result.isSaved.toggle()
        try? modelContext.save()
        savedFeedback = true
        let feedback = UIImpactFeedbackGenerator(style: .medium)
        feedback.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            savedFeedback = false
        }
    }
}
