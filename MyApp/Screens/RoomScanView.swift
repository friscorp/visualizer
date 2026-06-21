import SwiftUI
import UIKit
import RoomPlan
import simd

// SwiftUI wrapper — shown as a full-screen sheet
struct RoomScanView: View {
    let onComplete: (Room) -> Void
    @State private var isProcessing = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            RoomScanRepresentable(
                onComplete: onComplete,
                isProcessing: $isProcessing,
                errorMessage: $errorMessage
            )

            if isProcessing {
                ProgressView("Processing scan…")
                    .padding(16)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .padding(.bottom, 48)
            }

            if let msg = errorMessage {
                Text("Error: \(msg)")
                    .font(.callout)
                    .foregroundStyle(.white)
                    .padding(16)
                    .background(Color.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 12))
                    .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - UIViewControllerRepresentable

private struct RoomScanRepresentable: UIViewControllerRepresentable {
    let onComplete: (Room) -> Void
    @Binding var isProcessing: Bool
    @Binding var errorMessage: String?

    func makeUIViewController(context: Context) -> RoomScanViewController {
        RoomScanViewController(
            onComplete: onComplete,
            setProcessing: { isProcessing = $0 },
            setError: { errorMessage = $0 }
        )
    }

    func updateUIViewController(_ uiViewController: RoomScanViewController, context: Context) {}
}

// MARK: - UIViewController

final class RoomScanViewController: UIViewController {
    private let onComplete: (Room) -> Void
    private let setProcessing: (Bool) -> Void
    private let setError: (String?) -> Void

    private var captureView: RoomCaptureView!
    private let roomBuilder = RoomBuilder(options: [.beautifyObjects])

    init(onComplete: @escaping (Room) -> Void,
         setProcessing: @escaping (Bool) -> Void,
         setError: @escaping (String?) -> Void) {
        self.onComplete = onComplete
        self.setProcessing = setProcessing
        self.setError = setError
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        captureView = RoomCaptureView(frame: view.bounds)
        captureView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        captureView.delegate = self
        captureView.captureSession.delegate = self
        view.addSubview(captureView)
        addDoneButton()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        captureView.captureSession.run(configuration: RoomCaptureSession.Configuration())
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        captureView.captureSession.stop()
    }

    private func addDoneButton() {
        var cfg = UIButton.Configuration.filled()
        cfg.title = "Done Scanning"
        cfg.cornerStyle = .capsule
        let btn = UIButton(configuration: cfg)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(stopScan), for: .touchUpInside)
        view.addSubview(btn)
        NSLayoutConstraint.activate([
            btn.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            btn.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            btn.widthAnchor.constraint(greaterThanOrEqualToConstant: 180)
        ])
    }

    @objc private func stopScan() {
        captureView.captureSession.stop()
    }
}

// MARK: - RoomCaptureViewDelegate

extension RoomScanViewController: RoomCaptureViewDelegate {
    // Return false to suppress the built-in 3D preview; we process raw data ourselves.
    func captureView(shouldPresent roomDataForProcessing: CapturedRoomData,
                     error: (any Error)?) -> Bool {
        return false
    }
}

// MARK: - RoomCaptureSessionDelegate

extension RoomScanViewController: RoomCaptureSessionDelegate {
    func captureSession(_ session: RoomCaptureSession,
                        didEndWith data: CapturedRoomData,
                        error: (any Error)?) {
        if let error {
            DispatchQueue.main.async { self.setError(error.localizedDescription) }
            return
        }
        DispatchQueue.main.async { self.setProcessing(true) }
        Task {
            do {
                let captured = try await roomBuilder.capturedRoom(from: data)
                let room = Room(from: captured)
                await MainActor.run {
                    self.setProcessing(false)
                    self.onComplete(room)
                }
            } catch {
                await MainActor.run {
                    self.setProcessing(false)
                    self.setError(error.localizedDescription)
                }
            }
        }
    }
}

// MARK: - CapturedRoom → Room

extension Room {
    init(from captured: CapturedRoom) {
        let dims = Room.dimensions(from: captured)

        var features: [RoomFeature] = []
        captured.walls.forEach    { features.append(RoomFeature(from: $0, kind: .wall)) }
        captured.doors.forEach    { features.append(RoomFeature(from: $0, kind: .door)) }
        captured.windows.forEach  { features.append(RoomFeature(from: $0, kind: .window)) }
        captured.openings.forEach { features.append(RoomFeature(from: $0, kind: .opening)) }

        self.init(
            id: UUID(),
            name: "Scanned Room",
            dimensions: dims,
            features: features,
            scanDate: Date(),
            constraints: []
        )
    }

    // Estimate room bounding box from wall endpoint positions in the XZ plane.
    private static func dimensions(from captured: CapturedRoom) -> Dimensions {
        var points: [(x: Float, z: Float)] = []
        for wall in captured.walls {
            let cx = wall.transform.columns.3.x
            let cz = wall.transform.columns.3.z
            let half = wall.dimensions.x / 2
            // Local X axis of the wall gives its length direction
            let ax = wall.transform.columns.0.x
            let az = wall.transform.columns.0.z
            points.append((cx + half * ax, cz + half * az))
            points.append((cx - half * ax, cz - half * az))
        }
        guard !points.isEmpty else {
            return Dimensions(widthMeters: 3.9624, depthMeters: 3.3528, heightMeters: 2.4384)
        }
        let minX = points.map(\.x).min()!, maxX = points.map(\.x).max()!
        let minZ = points.map(\.z).min()!, maxZ = points.map(\.z).max()!
        let height = captured.walls.map { $0.dimensions.y }.max() ?? 2.4384
        return Dimensions(
            widthMeters: Double(maxX - minX),
            depthMeters: Double(maxZ - minZ),
            heightMeters: Double(height)
        )
    }
}

extension RoomFeature {
    init(from surface: CapturedRoom.Surface, kind: FeatureKind) {
        let ax = surface.transform.columns.0.x
        let az = surface.transform.columns.0.z
        self.init(
            id: UUID(),
            kind: kind,
            widthMeters: Double(surface.dimensions.x),
            heightMeters: Double(surface.dimensions.y),
            positionX: Double(surface.transform.columns.3.x),
            positionZ: Double(surface.transform.columns.3.z),
            rotationY: Double(atan2(az, ax))
        )
    }
}
