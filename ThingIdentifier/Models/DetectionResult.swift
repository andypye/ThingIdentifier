import Foundation
import CoreGraphics

struct DetectionResult: Identifiable {
    let id = UUID()
    let label: String
    let confidence: Float
    let boundingBox: CGRect  // In Vision coordinates (origin bottom-left, normalized 0-1)

    var confidencePercentage: String {
        String(format: "%.1f%%", confidence * 100)
    }
}
