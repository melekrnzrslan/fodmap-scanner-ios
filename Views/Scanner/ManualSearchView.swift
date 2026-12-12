import SwiftUI

// MARK: - Manual Search View
// Shown when barcode can't be read. User types the barcode number.

struct ManualSearchView: View {
    let onBarcodeSubmit: (String) -> Void

    @State private var barcodeText: String = ""
    @State private var isValid: Bool = false
    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.lg) {
                // Icon
                Image(systemName: "barcode")
                    .font(.system(size: 48))
                    .foregroundStyle(Color.brandPrimary)
                    .padding(.top, Spacing.xl)

                VStack(spacing: 8) {
                    Text("Enter Barcode Manually")
                        .font(.appTitle2)
                        .foregroundStyle(Color.textPrimary)
                    Text("Type the numbers under the barcode.")
                        .font(.appSubhead)
                        .foregroundStyle(Color.textSecondary)
                }

                // Input
                HStack {
                    Image(systemName: "barcode.viewfinder")
                        .foregroundStyle(Color.textTertiary)
                    TextField("e.g. 7394376616526", text: $barcodeText)
                        .keyboardType(.numberPad)
                        .font(.appMono)
                        .focused($isFocused)
                        .onChange(of: barcodeText) { _, new in
                            barcodeText = String(new.filter { $0.isNumber }.prefix(14))
                            isValid = barcodeText.count >= 8
                        }
                    if !barcodeText.isEmpty {
                        Button(action: { barcodeText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                }
                .padding(Spacing.md)
                .background(Color.surfaceInput)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                .padding(.horizontal, Spacing.containerMargin)

                PrimaryButton(
                    title: "Search Product",
                    isDisabled: !isValid
                ) {
                    guard isValid else { return }
                    onBarcodeSubmit(barcodeText)
                }
                .padding(.horizontal, Spacing.containerMargin)

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.brandPrimary)
                }
            }
            .onAppear { isFocused = true }
        }
    }
}

#Preview {
    ManualSearchView { _ in }
}
