import SwiftUI

// MARK: - Onboarding Screen 1: "Know what's safe. Instantly."
// Shows animated barcode scanning illustration.

struct Onboarding1ScannerView: View {
    let onNext: () -> Void

    @State private var scanLineOffset: CGFloat = -60
    @State private var iconScale: CGFloat = 0.8
    @State private var iconOpacity: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Illustration
            illustrationArea
                .padding(.bottom, 48)

            // Copy
            VStack(spacing: 12) {
                Text("Know what's safe.\nInstantly.")
                    .font(.appTitle1)
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)

                Text("Point at any food label. Get an\nanswer in seconds.")
                    .font(.appBody)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Spacing.xl)

            Spacer()

            // CTA
            PrimaryButton(title: "Next →", action: onNext)
                .padding(.horizontal, Spacing.containerMargin)
                .padding(.bottom, 48)
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.5)) {
                iconOpacity = 1
                iconScale   = 1
            }
            withAnimation(
                .easeInOut(duration: 1.4)
                .repeatForever(autoreverses: true)
                .delay(0.4)
            ) {
                scanLineOffset = 60
            }
        }
    }

    // MARK: Illustration

    private var illustrationArea: some View {
        ZStack {
            // Phone frame
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.surfaceContainerHigh)
                .frame(width: 160, height: 220)

            // Inner screen
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.black.opacity(0.85))
                .frame(width: 140, height: 196)

            // Viewfinder corners
            viewfinderCorners

            // Animated scan line
            Rectangle()
                .fill(Color.brandPrimary.opacity(0.8))
                .frame(width: 100, height: 2)
                .offset(y: scanLineOffset)
                .clipShape(
                    RoundedRectangle(cornerRadius: 1)
                )

            // Barcode icon inside frame
            Image(systemName: "barcode")
                .font(.system(size: 36))
                .foregroundStyle(Color.brandPrimary.opacity(0.6))
        }
        .scaleEffect(iconScale)
        .opacity(iconOpacity)
        .frame(height: 260)
    }

    private var viewfinderCorners: some View {
        ZStack {
            // Top-left
            Path { p in
                p.move(to: CGPoint(x: -50, y: -46))
                p.addLine(to: CGPoint(x: -50, y: -60))
                p.addLine(to: CGPoint(x: -36, y: -60))
            }
            .stroke(Color.brandPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Top-right
            Path { p in
                p.move(to: CGPoint(x: 36, y: -60))
                p.addLine(to: CGPoint(x: 50, y: -60))
                p.addLine(to: CGPoint(x: 50, y: -46))
            }
            .stroke(Color.brandPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Bottom-left
            Path { p in
                p.move(to: CGPoint(x: -50, y: 46))
                p.addLine(to: CGPoint(x: -50, y: 60))
                p.addLine(to: CGPoint(x: -36, y: 60))
            }
            .stroke(Color.brandPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))

            // Bottom-right
            Path { p in
                p.move(to: CGPoint(x: 36, y: 60))
                p.addLine(to: CGPoint(x: 50, y: 60))
                p.addLine(to: CGPoint(x: 50, y: 46))
            }
            .stroke(Color.brandPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
        }
    }
}

#Preview {
    Onboarding1ScannerView(onNext: {})
}
