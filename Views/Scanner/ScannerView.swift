import SwiftUI
import SwiftData

// MARK: - Scanner View (Tab 1)
// Main scanner screen. Camera live view + overlay + manual entry.

@MainActor
struct ScannerView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var prefs = UserPreferences.shared
    @StateObject private var subscriptions = SubscriptionManager.shared

    @State private var isFlashOn: Bool = false
    @State private var showManualEntry: Bool = false
    @State private var showResult: Bool = false
    @State private var showPaywall: Bool = false
    @State private var currentResult: ScanResult? = nil
    @State private var isProcessing: Bool = false
    @State private var errorMessage: String? = nil
    @State private var processingBarcode: String = ""

    var body: some View {
        ZStack {
            // Camera
            if !showResult {
                BarcodeScannerView { barcode in
                    handleBarcode(barcode)
                }
                .ignoresSafeArea()

                ScannerOverlayView(
                    onFlashToggle: toggleFlash,
                    onManualEntry: { showManualEntry = true },
                    isFlashOn: isFlashOn
                )
            }

            // Processing indicator
            if isProcessing {
                processingOverlay
            }

            // Error toast
            if let msg = errorMessage {
                VStack {
                    Spacer()
                    ErrorToast(message: msg) { errorMessage = nil }
                        .padding(.horizontal, Spacing.md)
                        .padding(.bottom, 100)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: errorMessage != nil)
            }

            // Top bar
            if !showResult {
                topBar
            }
        }
        .sheet(isPresented: $showManualEntry) {
            ManualSearchView { barcode in
                showManualEntry = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    handleBarcode(barcode)
                }
            }
        }
        .fullScreenCover(isPresented: $showResult) {
            if let result = currentResult {
                ResultView(result: result) {
                    showResult = false
                    currentResult = nil
                }
            }
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView(onDismiss: { showPaywall = false })
        }
    }

    // MARK: Top Bar

    private var topBar: some View {
        VStack {
            HStack {
                Text("FODMAP Scanner")
                    .font(.appHeadline)
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.horizontal, Spacing.containerMargin)
            .padding(.top, 56)
            Spacer()
        }
    }

    // MARK: Processing Overlay

    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(spacing: 16) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
                Text("Analyzing ingredients…")
                    .font(.appSubhead)
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: Barcode Handler

    private func handleBarcode(_ barcode: String) {
        guard !isProcessing, barcode != processingBarcode else { return }

        // Scan limit check (free tier)
        guard prefs.canScan(isPremium: KeychainManager.shared.isPremium) else {
            showPaywall = true
            return
        }

        processingBarcode = barcode
        isProcessing = true
        errorMessage = nil

        Task {
            do {
                let product = try await OpenFoodFactsService.shared.fetchProduct(barcode: barcode)
                let analysis = FODMAPAnalyzer.shared.analyze(
                    product: product,
                    strictMode: prefs.strictMode
                )

                let result = ScanResult(
                    barcode: barcode,
                    productName: product.productName,
                    brandName: product.brandName,
                    imageURL: product.imageURL,
                    fodmapStatus: analysis.overallStatus,
                    triggerIngredients: analysis.triggersFound.map { $0.matchedRecord.name },
                    allIngredients: analysis.allAnalyzed.map { $0.rawName }
                )
                modelContext.insert(result)
                try? modelContext.save()
                prefs.recordScan()

                currentResult = result
                isProcessing = false
                processingBarcode = ""
                showResult = true

            } catch FoodAPIError.productNotFound {
                isProcessing = false
                processingBarcode = ""
                errorMessage = "Product not found. Try entering the barcode manually."
            } catch FoodAPIError.timeout {
                isProcessing = false
                processingBarcode = ""
                errorMessage = "Connection timed out. Check your internet connection."
            } catch {
                isProcessing = false
                processingBarcode = ""
                print("❌ [Scanner] Unexpected error: \(error)")
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: Flash

    private func toggleFlash() {
        isFlashOn.toggle()
        // AVCaptureDevice torch toggling handled in BarcodeScannerView (device only)
    }
}

// MARK: - Error Toast

private struct ErrorToast: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(Color.appError)
            Text(message)
                .font(.appSubhead)
                .foregroundStyle(Color.textPrimary)
            Spacer()
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(Spacing.md)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
    }
}
