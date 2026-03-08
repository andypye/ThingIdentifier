import SwiftUI
import CoreVideo

@MainActor
final class ObjectDetectionViewModel: ObservableObject {
    @Published var detections: [DetectionResult] = []
    @Published var errorMessage: String?

    let cameraManager = CameraManager()
    private let detector = ObjectDetector()
    private var isProcessingFrame = false

    /// Timestamp of the last frame that contained detections.
    /// Boxes stay visible for `detectionHoldDuration` seconds after the last hit.
    private var lastDetectionTime: Date = .distantPast
    private let detectionHoldDuration: TimeInterval = 0.8

    func startDetection() async {
        await cameraManager.requestPermission()

        cameraManager.onFrameCaptured = { [weak self] pixelBuffer in
            Task { [weak self] in
                await self?.processFrame(pixelBuffer)
            }
        }

        cameraManager.startSession()
    }

    func stopDetection() {
        cameraManager.stopSession()
        detections = []
    }

    private func processFrame(_ pixelBuffer: CVPixelBuffer) async {
        guard !isProcessingFrame else { return }
        isProcessingFrame = true
        defer { isProcessingFrame = false }

        do {
            let results = try await detector.detect(pixelBuffer: pixelBuffer)
            if !results.isEmpty {
                detections = results
                lastDetectionTime = Date()
            } else if Date().timeIntervalSince(lastDetectionTime) > detectionHoldDuration {
                detections = []
            }
            // else: keep showing previous detections while within hold window
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
