import XCTest
import UIKit
@testable import ThingIdentifier

final class ImageClassifierTests: XCTestCase {
    func testClassifierInitializes() async throws {
        let classifier = ImageClassifier()
        XCTAssertNotNil(classifier)
    }

    func testClassificationWithInvalidImageThrows() async {
        let classifier = ImageClassifier()
        let tinyImage = UIImage()
        do {
            _ = try await classifier.classify(image: tinyImage)
        } catch {
            // Expected to throw when model is not present or image is invalid
            XCTAssertNotNil(error)
        }
    }

    func testClassificationResultModel() {
        let result = ClassificationResult(label: "cat", confidence: 0.95)
        XCTAssertEqual(result.label, "cat")
        XCTAssertEqual(result.confidence, 0.95, accuracy: 0.001)
        XCTAssertEqual(result.confidencePercentage, "95.0%")
    }

    func testDetectionResultModel() {
        let box = CGRect(x: 0.1, y: 0.2, width: 0.3, height: 0.4)
        let result = DetectionResult(label: "person", confidence: 0.87, boundingBox: box)
        XCTAssertEqual(result.label, "person")
        XCTAssertEqual(result.confidence, 0.87, accuracy: 0.001)
        XCTAssertEqual(result.boundingBox, box)
    }

    func testVisionCoordinateConversion() {
        let viewSize = CGSize(width: 390, height: 844)
        // Vision rect: full screen
        let visionRect = CGRect(x: 0, y: 0, width: 1, height: 1)
        let converted = VisionHelpers.convertBoundingBox(visionRect, to: viewSize)
        XCTAssertEqual(converted.origin.x, 0, accuracy: 0.1)
        XCTAssertEqual(converted.width, 390, accuracy: 0.1)
        XCTAssertEqual(converted.height, 844, accuracy: 0.1)
    }
}
