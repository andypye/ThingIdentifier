import SwiftUI
import CoreVideo

@MainActor
final class ObjectDetectionViewModel: ObservableObject {
    @Published var detections: [DetectionResult] = []
    @Published var errorMessage: String?

    let cameraManager = CameraManager()
    private let detector = ObjectDetector()
    private var isProcessingFrame = false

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
            detections = try await detector.detect(pixelBuffer: pixelBuffer)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
