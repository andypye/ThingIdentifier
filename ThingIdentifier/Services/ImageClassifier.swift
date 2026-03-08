import Vision
import CoreML
import UIKit

actor ImageClassifier {
    private var model: VNCoreMLModel?

    init() {}

    private func loadModelIfNeeded() {
        guard model == nil else { return }
        guard let modelURL = Bundle.main.url(forResource: "MobileNetV2", withExtension: "mlmodelc") ??
              Bundle.main.url(forResource: "MobileNetV2", withExtension: "mlmodel") else {
            print("ImageClassifier: MobileNetV2 model not found in bundle")
            return
        }
        do {
            let mlModel = try MLModel(contentsOf: modelURL)
            model = try VNCoreMLModel(for: mlModel)
        } catch {
            print("ImageClassifier: Failed to load model: \(error)")
        }
    }

    func classify(image: UIImage) async throws -> [ClassificationResult] {
        loadModelIfNeeded()
        guard let model else {
            throw ClassifierError.modelNotLoaded
        }

        guard let ciImage = image.ciImage ?? CIImage(image: image) else {
            throw ClassifierError.invalidImage
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let results = (request.results as? [VNClassificationObservation] ?? [])
                    .prefix(3)
                    .map { ClassificationResult(label: $0.identifier, confidence: $0.confidence) }
                continuation.resume(returning: Array(results))
            }
            request.imageCropAndScaleOption = .centerCrop

            let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

enum ClassifierError: LocalizedError {
    case modelNotLoaded
    case invalidImage

    var errorDescription: String? {
        switch self {
        case .modelNotLoaded: return "Classification model not loaded. Please add MobileNetV2.mlmodel to the MLModels group."
        case .invalidImage: return "Unable to process the selected image."
        }
    }
}
