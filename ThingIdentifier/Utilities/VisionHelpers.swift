import CoreGraphics

enum VisionHelpers {
    /// Converts a Vision bounding box (origin bottom-left, normalized) to a SwiftUI rect
    /// within the given view size (origin top-left).
    static func convertBoundingBox(_ visionRect: CGRect, to viewSize: CGSize) -> CGRect {
        let x = visionRect.minX * viewSize.width
        let y = (1 - visionRect.maxY) * viewSize.height
        let width = visionRect.width * viewSize.width
        let height = visionRect.height * viewSize.height
        return CGRect(x: x, y: y, width: width, height: height)
    }
}
