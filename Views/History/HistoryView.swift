import SwiftUI
import SwiftData

// MARK: - History View (Tab 2)
// Free: last 5 scans shown. Premium: all scans.
// Design matches stitch mockup: date-grouped list with small status badges.

struct HistoryView: View {
    @Query(sort: \ScanResult.scannedAt, order: .reverse) private var allResults: [ScanResult]
    @StateObject private var subscriptions = SubscriptionManager.shared
    @State private var showPaywall = false
    @State private var selectedResult: ScanResult? = nil

    private let freeLimit = 5

    private var displayedResults: [ScanResult] {
        if KeychainManager.shared.isPremium {
            return allResults
        }
        return Array(allResults.prefix(freeLimit))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()

                if allResults.isEmpty {
                    emptyState
                } else {
                    listContent
                }
            }
            .navigationTitle("Recent Scans")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedResult) { result in
            ResultView(result: result, onScanAnother: {
                selectedResult = nil
            })
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(onDismiss: { showPaywall = false })
        }
    }

    // MARK: List Content

    private var listContent: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(displayedResults.enumerated()), id: \.element.id) { i, result in
                    HistoryRow(result: result)
                        .onTapGesture { selectedResult = result }
                    Divider()
                        .padding(.leading, Spacing.containerMargin + 52)
                }

                // Lock gate after free limit
                if !KeychainManager.shared.isPremium && allResults.count > freeLimit {
                    lockedGate
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 2)
            .padding(.horizontal, Spacing.containerMargin)
            .padding(.top, Spacing.md)
        }
    }

    // MARK: Lock Gate

    private var lockedGate: some View {
        Button(action: { showPaywall = true }) {
            HStack {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.textTertiary)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock to see all history")
                        .font(.appSubhead)
                        .foregroundStyle(Color.textPrimary)
                    Text("\(allResults.count - freeLimit) more scans hidden")
                        .font(.appCaption)
                        .foregroundStyle(Color.textSecondary)
                }

                Spacer()

                Text("Upgrade")
                    .font(.appLabelCaps)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.brandPrimary)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, Spacing.containerMargin)
            .frame(minHeight: 56)
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 48))
                .foregroundStyle(Color.textTertiary)
            Text("No scans yet")
                .font(.appTitle2)
                .foregroundStyle(Color.textPrimary)
            Text("Your scan history will appear here.")
                .font(.appSubhead)
                .foregroundStyle(Color.textSecondary)
        }
    }
}

// MARK: - History Row

private struct HistoryRow: View {
    let result: ScanResult

    var body: some View {
        HStack(spacing: 12) {
            SmallStatusBadge(status: result.statusEnum)
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(result.productName)
                    .font(.appBody)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)
                Text(result.displayBrand)
                    .font(.appCaption)
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(result.relativeDate)
                .font(.appCaption)
                .foregroundStyle(Color.textTertiary)
        }
        .padding(.horizontal, Spacing.containerMargin)
        .frame(minHeight: 60)
    }
}
