import SwiftUI
import SwiftData

// MARK: - Saved View (Tab 3)
// Grid of saved products. Free: 3 items max. Premium: unlimited.

struct SavedView: View {
    @Query(
        filter: #Predicate<ScanResult> { $0.isSaved == true },
        sort: \ScanResult.scannedAt, order: .reverse
    ) private var savedResults: [ScanResult]

    @StateObject private var subscriptions = SubscriptionManager.shared
    @State private var showPaywall = false
    @State private var selectedResult: ScanResult? = nil

    private let freeLimit = 3
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    private var displayedItems: [ScanResult] {
        KeychainManager.shared.isPremium ? savedResults : Array(savedResults.prefix(freeLimit))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                if savedResults.isEmpty {
                    emptyState
                } else {
                    gridContent
                }
            }
            .navigationTitle("Saved Foods")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedResult) { result in
            ResultView(result: result, onScanAnother: { selectedResult = nil })
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(onDismiss: { showPaywall = false })
        }
    }

    // MARK: Grid

    private var gridContent: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Spacing.md) {
                ForEach(displayedItems) { result in
                    SavedCard(result: result)
                        .onTapGesture { selectedResult = result }
                }

                // Locked slot(s)
                if !KeychainManager.shared.isPremium && savedResults.count >= freeLimit {
                    lockedCard
                }
            }
            .padding(Spacing.containerMargin)
        }
    }

    // MARK: Locked Card

    private var lockedCard: some View {
        Button(action: { showPaywall = true }) {
            VStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                        .fill(Color.surfaceCard)
                        .aspectRatio(1, contentMode: .fit)
                    VStack(spacing: 8) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Color.textTertiary)
                        Text("Upgrade\nfor more")
                            .font(.appCaption)
                            .foregroundStyle(Color.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }

                Text("Unlock all")
                    .font(.appCaption)
                    .foregroundStyle(Color.brandPrimary)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bookmark.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.textTertiary)
            Text("No saved foods")
                .font(.appTitle2)
                .foregroundStyle(Color.textPrimary)
            Text("Tap the bookmark icon on any\nscan result to save it here.")
                .font(.appSubhead)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Saved Card

private struct SavedCard: View {
    let result: ScanResult

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Image or placeholder
            ZStack {
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                    .fill(result.statusEnum.backgroundColor)
                    .aspectRatio(1, contentMode: .fit)

                if result.imageURL.isEmpty {
                    Image(systemName: "photo")
                        .font(.system(size: 28))
                        .foregroundStyle(result.statusEnum.color.opacity(0.5))
                } else {
                    AsyncImage(url: URL(string: result.imageURL)) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        default:
                            Image(systemName: "photo")
                                .font(.system(size: 28))
                                .foregroundStyle(result.statusEnum.color.opacity(0.5))
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
                }

                // Status badge overlay
                VStack {
                    HStack {
                        Spacer()
                        SmallStatusBadge(status: result.statusEnum)
                            .padding(8)
                    }
                    Spacer()
                }
            }

            // Text info
            Text(result.productName)
                .font(.appSubhead)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(result.displayBrand)
                .font(.appCaption)
                .foregroundStyle(Color.textSecondary)
                .lineLimit(1)
        }
        .padding(Spacing.sm)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg + 4, style: .continuous))
        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}
