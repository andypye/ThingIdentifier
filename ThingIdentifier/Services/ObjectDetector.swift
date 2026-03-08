import Vision
import CoreML
import CoreVideo

actor ObjectDetector {
    private var model: VNCoreMLModel?

    init() {}

    private func loadModelIfNeeded() {
        guard model == nil else { return }
        guard let modelURL = Bundle.main.url(forResource: "YOLOv3Tiny", withExtension: "mlmodelc") ??
              Bundle.main.url(forResource: "YOLOv3Tiny", withExtension: "mlmodel") else {
            print("ObjectDetector: YOLOv3Tiny model not found in bundle")
            return
        }
        do {
            let mlModel = try MLModel(contentsOf: modelURL)
            model = try VNCoreMLModel(for: mlModel)
        } catch {
            print("ObjectDetector: Failed to load model: \(error)")
        }
    }

    func detect(pixelBuffer: CVPixelBuffer) async throws -> [DetectionResult] {
        loadModelIfNeeded()
        guard let model else {
            throw DetectorError.modelNotLoaded
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let results = (request.results as? [VNRecognizedObjectObservation] ?? [])
                    .map { observation -> DetectionResult in
                        let label = observation.labels.first?.identifier ?? "unknown"
                        let confidence = observation.labels.first?.confidence ?? 0
                        print("Detected: \(label) (\(String(format: "%.2f", confidence)))")
                        return DetectionResult(
                            label: label,
                            confidence: confidence,
                            boundingBox: observation.boundingBox
                        )
                    }
                    .filter { $0.confidence > 0.3 }
                continuation.resume(returning: results)
            }
            request.imageCropAndScaleOption = .scaleFill

            let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

enum DetectorError: LocalizedError {
    case modelNotLoaded

    var errorDescription: String? {
        switch self {
        case .modelNotLoaded: return "Detection model not loaded. Please add YOLOv3Tiny.mlmodel to the MLModels group."
        }
    }
}
