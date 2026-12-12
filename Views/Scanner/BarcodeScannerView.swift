import SwiftUI
import AVFoundation

// MARK: - Barcode Scanner View
// UIViewRepresentable → CameraPreviewView (UIView).
// CameraPreviewView IS the AVCaptureMetadataOutputObjectsDelegate
// so there is no weak-delegate bug.

struct BarcodeScannerView: UIViewRepresentable {
    let onBarcodeDetected: (String) -> Void

    func makeUIView(context: Context) -> CameraPreviewView {
        CameraPreviewView(onDetected: onBarcodeDetected)
    }

    func updateUIView(_ uiView: CameraPreviewView, context: Context) {}
}

// MARK: - CameraPreviewView

final class CameraPreviewView: UIView, AVCaptureMetadataOutputObjectsDelegate {

    private let onDetected: (String) -> Void
    private var session: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var lastValue: String = ""
    private var lastTime:  Date   = .distantPast

    init(onDetected: @escaping (String) -> Void) {
        self.onDetected = onDetected
        super.init(frame: .zero)
        backgroundColor = .black
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }

    // MARK: Lifecycle

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            startCamera()
        } else {
            stopCamera()
        }
    }

    deinit { session?.stopRunning() }

    // MARK: Camera Start

    private func startCamera() {
        #if targetEnvironment(simulator)
        setupSimulator()
        return
        #endif

        // If session already exists, just restart it (returning from another tab)
        if let existing = session {
            if !existing.isRunning {
                DispatchQueue.global(qos: .userInitiated).async {
                    existing.startRunning()
                }
            }
            return
        }

        // Check / request permission
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        print("📷 [Camera] Auth status: \(status.rawValue)") // 0=notDet 1=restricted 2=denied 3=authorized

        switch status {
        case .authorized:
            buildSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                print("📷 [Camera] Permission response: \(granted)")
                DispatchQueue.main.async {
                    if granted { self?.buildSession() }
                    else        { self?.showPermissionDenied() }
                }
            }
        default:
            print("❌ [Camera] Permission denied (status=\(status.rawValue))")
            showPermissionDenied()
        }
    }

    private func stopCamera() {
        guard let s = session, s.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { s.stopRunning() }
    }

    // MARK: Session Setup

    private func buildSession() {
        guard session == nil else { return }

        let s = AVCaptureSession()

        guard
            let device = AVCaptureDevice.default(for: .video),
            let input  = try? AVCaptureDeviceInput(device: device),
            s.canAddInput(input)
        else {
            print("❌ [Camera] Cannot create video input")
            return
        }
        s.addInput(input)

        let meta = AVCaptureMetadataOutput()
        guard s.canAddOutput(meta) else {
            print("❌ [Camera] Cannot add metadata output")
            return
        }
        s.addOutput(meta)
        // Deliver on main so we can call SwiftUI callbacks directly
        meta.setMetadataObjectsDelegate(self, queue: .main)
        meta.metadataObjectTypes = [.ean13, .ean8, .upce, .code128]

        let preview = AVCaptureVideoPreviewLayer(session: s)
        preview.videoGravity = .resizeAspectFill
        preview.frame = bounds
        layer.addSublayer(preview)

        self.previewLayer = preview
        self.session = s

        DispatchQueue.global(qos: .userInitiated).async { s.startRunning() }
        print("✅ [Camera] Session started")
    }

    // MARK: Barcode Delegate

    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput objects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard
            let obj   = objects.first as? AVMetadataMachineReadableCodeObject,
            let value = obj.stringValue,
            !value.isEmpty
        else { return }

        // Debounce: ignore same barcode within 2 s
        let now = Date()
        guard value != lastValue || now.timeIntervalSince(lastTime) > 2 else { return }
        lastValue = value
        lastTime  = now

        print("📷 [Camera] Barcode detected: \(value)")
        onDetected(value)
    }

    // MARK: Simulator Fallback

    private func setupSimulator() {
        backgroundColor = UIColor(white: 0.1, alpha: 1)
        let label = UILabel()
        label.text = "📷 Simulator — tap to test scan"
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 15)
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24)
        ])
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(simulateScan)))
    }

    @objc private func simulateScan() {
        onDetected("7394376616526") // Oatly Oat Milk — EAN-13
    }

    // MARK: Permission Denied UI

    private func showPermissionDenied() {
        backgroundColor = .black

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        let icon = UILabel()
        icon.text = "📷"
        icon.font = .systemFont(ofSize: 48)
        stack.addArrangedSubview(icon)

        let label = UILabel()
        label.text = "Camera Access Required\n\nFODMAP Scanner needs camera access to scan barcodes."
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 15)
        stack.addArrangedSubview(label)

        var config = UIButton.Configuration.filled()
        config.title = "Open Settings"
        config.baseForegroundColor = .white
        config.baseBackgroundColor = UIColor(red: 0.18, green: 0.55, blue: 0.43, alpha: 1)
        config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24)
        config.cornerStyle = .medium
        let button = UIButton(configuration: config)
        button.addTarget(self, action: #selector(openSettings), for: .touchUpInside)
        stack.addArrangedSubview(button)

        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32)
        ])
    }

    @objc private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
