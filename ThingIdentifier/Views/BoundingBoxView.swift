import SwiftUI

struct BoundingBoxView: View {
    let detections: [DetectionResult]
    let viewSize: CGSize

    private let colors: [Color] = [.red, .blue, .green, .orange, .purple, .yellow]

    var body: some View {
        Canvas { context, size in
            for (index, detection) in detections.enumerated() {
                let color = colors[index % colors.count]
                let rect = VisionHelpers.convertBoundingBox(detection.boundingBox, to: size)

                // Draw bounding box
                let path = Path(rect)
                context.stroke(path, with: .color(color), lineWidth: 2.5)

                // Draw label background
                let label = "\(detection.label) \(detection.confidencePercentage)"
                let font = Font.system(size: 13, weight: .semibold)
                let labelSize = CGSize(width: CGFloat(label.count) * 8, height: 22)
                let labelRect = CGRect(
                    x: rect.minX,
                    y: max(rect.minY - 24, 0),
                    width: labelSize.width,
                    height: labelSize.height
                )
                let bgPath = Path(labelRect)
                context.fill(bgPath, with: .color(color))

                // Draw label text
                context.draw(
                    Text(label)
                        .font(font)
                        .foregroundStyle(.white),
                    at: CGPoint(x: labelRect.midX, y: labelRect.midY)
                )
            }
        }
    }
}

#Preview {
    BoundingBoxView(
        detections: [
            DetectionResult(label: "cat", confidence: 0.95, boundingBox: CGRect(x: 0.2, y: 0.3, width: 0.4, height: 0.3))
        ],
        viewSize: CGSize(width: 390, height: 844)
    )
    .background(Color.black)
}
