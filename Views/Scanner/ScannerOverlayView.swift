import SwiftUI

// MARK: - Scanner Overlay View
// Darkened full-screen overlay with a clear 260×260 aperture.
// Green corner marks pulse subtly to indicate the scanner is active.

struct ScannerOverlayView: View {
    let onFlashToggle: () -> Void
    let onManualEntry: () -> Void
    let isFlashOn: Bool

    @State private var pulse: Bool = false

    private let apertureSize: CGFloat = 260
    private let cornerLength: CGFloat = 24
    private let cornerWidth:  CGFloat = 3

    var body: some View {
        ZStack {
            // Dark overlay with cutout
            darkOverlay

            // Corner marks
            apertureBorder
                .scaleEffect(pulse ? 1.02 : 1.0)
                .animation(
                    .easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                    value: pulse
                )

            // Hint text
            hintText

            // Top controls
            topControls
        }
        .onAppear { pulse = true }
    }

    // MARK: Subviews

    private var darkOverlay: some View {
        GeometryReader { geo in
            let cx = geo.size.width  / 2
            let cy = geo.size.height / 2
            let half = apertureSize / 2

            Canvas { context, size in
                // Full dark rect
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .color(Color.black.opacity(0.60))
                )
                // Clear the aperture (subtract) using rounded rect
                context.blendMode = .destinationOut
                let apertureRect = CGRect(
                    x: cx - half, y: cy - half,
                    width: apertureSize, height: apertureSize
                )
                context.fill(
                    Path(roundedRect: apertureRect, cornerRadius: 8),
                    with: .color(.black)
                )
            }
            .compositingGroup()
        }
        .ignoresSafeArea()
    }

    private var apertureBorder: some View {
        ZStack {
            ForEach(Corner.allCases, id: \.self) { corner in
                CornerMark(corner: corner, length: cornerLength, lineWidth: cornerWidth)
            }
        }
        .frame(width: apertureSize, height: apertureSize)
    }

    private var hintText: some View {
        VStack {
            Spacer()
                .frame(height: UIScreen.main.bounds.height / 2 + apertureSize / 2 + 20)
            Text("Center the barcode to scan")
                .font(.appSubhead)
                .foregroundStyle(.white)
        }
    }

    private var topControls: some View {
        VStack {
            HStack {
                Spacer()
                Button(action: onFlashToggle) {
                    Image(systemName: isFlashOn ? "bolt.fill" : "bolt.slash")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.top, 56)
            Spacer()
        }
    }
}

// MARK: - Corner Mark

private enum Corner: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight
}

private struct CornerMark: View {
    let corner: Corner
    let length: CGFloat
    let lineWidth: CGFloat

    var body: some View {
        GeometryReader { geo in
            Path { path in
                let w = geo.size.width
                let h = geo.size.height
                let half = lineWidth / 2

                switch corner {
                case .topLeft:
                    path.move(to: CGPoint(x: half, y: length))
                    path.addLine(to: CGPoint(x: half, y: half))
                    path.addLine(to: CGPoint(x: length, y: half))
                case .topRight:
                    path.move(to: CGPoint(x: w - length, y: half))
                    path.addLine(to: CGPoint(x: w - half, y: half))
                    path.addLine(to: CGPoint(x: w - half, y: length))
                case .bottomLeft:
                    path.move(to: CGPoint(x: half, y: h - length))
                    path.addLine(to: CGPoint(x: half, y: h - half))
                    path.addLine(to: CGPoint(x: length, y: h - half))
                case .bottomRight:
                    path.move(to: CGPoint(x: w - length, y: h - half))
                    path.addLine(to: CGPoint(x: w - half, y: h - half))
                    path.addLine(to: CGPoint(x: w - half, y: h - length))
                }
            }
            .stroke(Color.brandPrimary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        ScannerOverlayView(
            onFlashToggle: {},
            onManualEntry: {},
            isFlashOn: false
        )
    }
}
