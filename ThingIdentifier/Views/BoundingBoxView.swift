import SwiftUI

struct BoundingBoxView: View {
    let detections: [DetectionResult]
    let viewSize: CGSize

    // Distinct, readable colours
    private let palette: [Color] = [
        .init(red: 0.2, green: 0.8, blue: 0.4),   // green
        .init(red: 0.3, green: 0.7, blue: 1.0),   // blue
        .init(red: 1.0, green: 0.6, blue: 0.1),   // orange
        .init(red: 0.9, green: 0.3, blue: 0.5),   // pink
        .init(red: 0.7, green: 0.4, blue: 1.0),   // purple
        .init(red: 1.0, green: 0.9, blue: 0.2),   // yellow
    ]

    var body: some View {
        Canvas { context, size in
            for (index, detection) in detections.enumerated() {
                let color = palette[index % palette.count]
                let rect = VisionHelpers.convertBoundingBox(detection.boundingBox, to: size)

                // Box — rounded corners via path
                let boxPath = Path(roundedRect: rect, cornerRadius: 6)
                context.stroke(boxPath, with: .color(color), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

                // Subtle fill
                context.fill(boxPath, with: .color(color.opacity(0.08)))

                // Label pill
                let label = "\(detection.label.capitalized)  \(detection.confidencePercentage)"
                let fontSize: CGFloat = 12
                let paddingH: CGFloat = 8
                let paddingV: CGFloat = 4
                let charWidth: CGFloat = fontSize * 0.6
                let pillW = CGFloat(label.count) * charWidth + paddingH * 2
                let pillH = fontSize + paddingV * 2

                let pillX = min(rect.minX, size.width - pillW)
                let pillY = rect.minY > pillH + 4 ? rect.minY - pillH - 4 : rect.minY + 4

                let pillRect = CGRect(x: pillX, y: pillY, width: pillW, height: pillH)
                let pillPath = Path(roundedRect: pillRect, cornerRadius: pillH / 2)

                context.fill(pillPath, with: .color(color))

                context.draw(
                    Text(label)
                        .font(.system(size: fontSize, weight: .semibold))
                        .foregroundStyle(.black),
                    at: CGPoint(x: pillRect.midX, y: pillRect.midY)
                )
            }
        }
    }
}

#Preview {
    BoundingBoxView(
        detections: [
            DetectionResult(label: "cat", confidence: 0.95, boundingBox: CGRect(x: 0.1, y: 0.2, width: 0.4, height: 0.35)),
            DetectionResult(label: "dog", confidence: 0.72, boundingBox: CGRect(x: 0.55, y: 0.4, width: 0.35, height: 0.3))
        ],
        viewSize: CGSize(width: 390, height: 844)
    )
    .background(Color.black)
    .ignoresSafeArea()
}
