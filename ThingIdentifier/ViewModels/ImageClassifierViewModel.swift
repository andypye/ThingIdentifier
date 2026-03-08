import SwiftUI
import PhotosUI
import UIKit

@MainActor
final class ImageClassifierViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var results: [ClassificationResult] = []
    @Published var isClassifying = false
    @Published var errorMessage: String?
    @Published var showCamera = false
    @Published var photoItem: PhotosPickerItem?

    private let classifier = ImageClassifier()

    func classifyCurrentImage() async {
        guard let image = selectedImage else { return }
        isClassifying = true
        errorMessage = nil
        results = []

        do {
            results = try await classifier.classify(image: image)
        } catch {
            errorMessage = error.localizedDescription
        }

        isClassifying = false
    }

    func loadImage(from item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                selectedImage = image
                await classifyCurrentImage()
            }
        } catch {
            errorMessage = "Failed to load image: \(error.localizedDescription)"
        }
    }
}
