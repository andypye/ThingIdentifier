# ThingIdentifier

An iOS 17+ app for real-time image classification and object detection using CoreML, Vision, AVFoundation, and PhotosUI.

## Overview

ThingIdentifier lets you point your camera at things and instantly identify what they are. It has two modes:

- **Photo Mode**: Pick a photo from your library or take one with the camera, and the app classifies it using MobileNetV2, showing the top 3 predictions with confidence bars.
- **Live Detection Mode**: Uses the rear camera in real time to detect and label multiple objects simultaneously using YOLOv3Tiny, drawing bounding boxes directly on the camera feed.

## Features

- Image classification with MobileNetV2 (top-3 results with confidence bars)
- Real-time object detection with YOLOv3Tiny (bounding boxes + labels)
- Photo library picker and camera capture in Photo Mode
- Live camera feed with Canvas-rendered bounding box overlay
- MVVM architecture using Swift async/await and actors
- Graceful error handling when ML models are not present
- iOS 17+ SwiftUI native UI

## Architecture

The project follows MVVM with a clean service layer:

```
ThingIdentifier/
├── App/
│   └── ThingIdentifierApp.swift          # @main entry point
├── Views/
│   ├── ContentView.swift                 # Root view, mode switcher
│   ├── PhotoModeView.swift               # Photo picker + classification results
│   ├── LiveDetectionView.swift           # Camera feed + bounding box overlay
│   ├── CameraPreviewView.swift           # UIViewRepresentable AVCaptureVideoPreviewLayer
│   └── BoundingBoxView.swift             # Canvas-based bounding box renderer
├── ViewModels/
│   ├── ImageClassifierViewModel.swift    # Photo mode state + classification orchestration
│   └── ObjectDetectionViewModel.swift   # Live mode state + frame processing
├── Services/
│   ├── ImageClassifier.swift             # Actor wrapping VNCoreMLRequest for classification
│   ├── ObjectDetector.swift              # Actor wrapping VNCoreMLRequest for detection
│   └── CameraManager.swift              # AVCaptureSession + frame callback
├── Models/
│   ├── ClassificationResult.swift        # label + confidence value type
│   └── DetectionResult.swift            # label + confidence + boundingBox value type
├── Utilities/
│   ├── VisionHelpers.swift              # Vision→SwiftUI coordinate conversion
│   └── UIImage+CIImage.swift           # UIImage convenience extension
└── MLModels/
    └── README_MODELS.md                 # Instructions for adding .mlmodel files
```

Both `ImageClassifier` and `ObjectDetector` are Swift `actor` types to safely isolate model loading and inference from the main thread. ViewModels are `@MainActor` classes that drive SwiftUI state.

## CoreML Pipeline (Photo Classification)

1. User selects or captures a photo
2. `ImageClassifierViewModel.loadImage(from:)` loads the `PhotosPickerItem` as `Data` → `UIImage`
3. `ImageClassifier.classify(image:)` (actor) creates a `VNCoreMLRequest` using the loaded `MobileNetV2` model
4. Vision performs the request on a `CIImage` derived from the `UIImage`
5. Results (`VNClassificationObservation`) are mapped to `ClassificationResult` structs (top 3)
6. ViewModel publishes results; SwiftUI renders `ResultRowView` with animated confidence bars

## Vision Detection Pipeline (Live Camera)

1. `ObjectDetectionViewModel.startDetection()` requests camera permission via `CameraManager`
2. `CameraManager` configures an `AVCaptureSession` with `AVCaptureVideoDataOutput` at 720p
3. Each frame fires `captureOutput(_:didOutput:from:)` → pixel buffer delivered to the ViewModel
4. `ObjectDetector.detect(pixelBuffer:)` (actor) runs `VNCoreMLRequest` on the pixel buffer
5. `VNRecognizedObjectObservation` results are filtered to >30% confidence and mapped to `DetectionResult`
6. Vision bounding boxes (origin bottom-left, normalized 0–1) are converted to SwiftUI coordinates by `VisionHelpers.convertBoundingBox(_:to:)`
7. `BoundingBoxView` renders boxes and labels using SwiftUI `Canvas` for smooth per-frame drawing

## Running the Project

### Prerequisites

- Xcode 15 or later
- iOS 17+ device or simulator (camera features require a physical device)

### ML Model Setup (Required)

The ML model binary files are not included in this repository. You must download them manually:

**MobileNetV2** (Image Classification):
1. Visit https://developer.apple.com/machine-learning/models/
2. Find "MobileNetV2" and download the `.mlmodel` file
3. Drag `MobileNetV2.mlmodel` into the `MLModels` group in Xcode
4. Ensure "Add to target: ThingIdentifier" is checked

**YOLOv3Tiny** (Object Detection):
1. Visit https://developer.apple.com/machine-learning/models/
2. Find "YOLOv3Tiny" in the Object Detection section and download
3. Drag `YOLOv3Tiny.mlmodel` into the `MLModels` group in Xcode
4. Ensure "Add to target: ThingIdentifier" is checked

Xcode automatically compiles `.mlmodel` files into `.mlmodelc` bundles at build time.

### Build and Run

1. Open `ThingIdentifier.xcodeproj` in Xcode
2. Add the ML models as described above
3. Select your target device or simulator
4. Press Cmd+R to build and run
5. Grant camera and photo library permissions when prompted

Note: The app runs without ML models — it will show error messages indicating the models are missing. All UI navigation and camera preview work independently of the models.

## Future Improvements

- **Custom CoreML models**: Train domain-specific classifiers with Create ML for specialized identification (plants, animals, products)
- **Confidence threshold UI**: Slider to adjust the 30% detection cutoff in real time
- **Detection history**: Save identified objects with timestamps and photos to a local SwiftData store
- **Share sheet**: Export classification results or annotated detection screenshots
- **Accessibility**: VoiceOver announcements for detected objects
- **iPad layout**: Adapt the UI for larger screens with a side-by-side results panel
- **Model download**: Integrate `CoreML.MLModel` remote compilation to download models on first launch instead of bundling them
- **Batch classification**: Support drag-and-drop of multiple images for bulk classification
