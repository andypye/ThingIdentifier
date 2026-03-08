import Foundation

struct ClassificationResult: Identifiable {
    let id = UUID()
    let label: String
    let confidence: Float

    var confidencePercentage: String {
        String(format: "%.1f%%", confidence * 100)
    }
}
