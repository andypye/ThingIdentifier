# ThingIdentifier -- Claude Prompt (v3)

You are a **senior iOS engineer specializing in CoreML and Vision**.

Generate a **complete iOS repository** for an app called
**ThingIdentifier**.

This project demonstrates **CoreML + Vision image classification AND
real-time object detection**.

Follow all instructions carefully.

------------------------------------------------------------------------

## PROJECT GOAL

Create an iOS app that can:

1.  Take a photo
2.  Choose a photo from the library
3.  Classify the image using CoreML
4.  Display predictions

AND

5.  Run **real-time object detection from the camera**
6.  Draw **bounding boxes around detected objects**

------------------------------------------------------------------------

## TECH STACK

Language: Swift\
UI: SwiftUI

Frameworks:

CoreML\
Vision\
AVFoundation\
PhotosUI

Minimum iOS version:

iOS 17

Architecture:

MVVM

Concurrency:

Swift async/await

------------------------------------------------------------------------

## APP FEATURES

### MODE 1 --- PHOTO CLASSIFICATION

User:

• Takes photo\
• Selects photo

App:

Runs CoreML classifier.

Displays:

Top prediction\
Confidence score\
Top 3 results

------------------------------------------------------------------------

### MODE 2 --- LIVE OBJECT DETECTION

App runs camera feed.

For each frame:

1.  Send frame to Vision
2.  Run object detection
3.  Draw bounding boxes
4.  Label detected objects

Bounding boxes should update in real time.

------------------------------------------------------------------------

## MODEL

Classification model:

MobileNetV2

Detection model:

Use a lightweight detection model such as:

YOLOv3Tiny\
SSD MobileNet

Place models in:

MLModels/

------------------------------------------------------------------------

## UI STRUCTURE

Main screen:

Segmented control:

Photo Mode \| Live Detection

------------------------------------------------------------------------

### PHOTO MODE

Layout:

Image preview

Buttons:

Take Photo\
Choose Photo

Prediction results below image.

------------------------------------------------------------------------

### LIVE MODE

Full-screen camera preview.

Overlay layer draws:

Bounding boxes\
Labels

------------------------------------------------------------------------

## PROJECT STRUCTURE

ThingIdentifier/

README.md\
.gitignore

ThingIdentifier.xcodeproj

ThingIdentifier/

App/ ThingIdentifierApp.swift

Views/ ContentView.swift PhotoModeView.swift LiveDetectionView.swift
CameraPreviewView.swift BoundingBoxView.swift

ViewModels/ ImageClassifierViewModel.swift
ObjectDetectionViewModel.swift

Services/ ImageClassifier.swift ObjectDetector.swift CameraManager.swift

Models/ ClassificationResult.swift DetectionResult.swift

Utilities/ VisionHelpers.swift UIImage+CIImage.swift

MLModels/ MobileNetV2.mlmodel YOLOv3Tiny.mlmodel

Assets.xcassets

Tests/

ImageClassifierTests.swift

------------------------------------------------------------------------

## CLASSIFIER SERVICE

ImageClassifier

async function:

func classify(image: UIImage) async throws -\> \[ClassificationResult\]

Must use:

VNCoreMLModel\
VNCoreMLRequest\
VNImageRequestHandler

------------------------------------------------------------------------

## DETECTION SERVICE

ObjectDetector

Uses:

VNCoreMLRequest\
VNRecognizedObjectObservation

Returns:

Detected objects with:

label\
confidence\
bounding box

------------------------------------------------------------------------

## CAMERA PIPELINE

CameraManager must:

Use AVFoundation.

Capture frames via:

AVCaptureVideoDataOutput

Convert frames to:

CVPixelBuffer

Send frames to Vision pipeline.

------------------------------------------------------------------------

## BOUNDING BOX RENDERING

Overlay bounding boxes using SwiftUI.

BoundingBoxView draws:

Rectangle\
Label\
Confidence score

Coordinates must convert from Vision coordinates to screen coordinates.

------------------------------------------------------------------------

## DEBUGGING FEATURES

Print detected objects to console.

Example:

Detected: person (0.94)

------------------------------------------------------------------------

## UNIT TESTS

Tests should verify:

• Classifier loads\
• Predictions return\
• Detection pipeline runs

------------------------------------------------------------------------

## README REQUIREMENTS

Include sections:

Overview\
Features\
Architecture\
CoreML pipeline\
Vision detection pipeline\
Running the project\
Future improvements

------------------------------------------------------------------------

## GITIGNORE

Standard Xcode gitignore.

------------------------------------------------------------------------

## OUTPUT FORMAT

Your response must include:

1.  Bash script to generate repo structure\
2.  Full contents of every file\
3.  File names clearly labelled\
4.  Code blocks for each file

------------------------------------------------------------------------

## FINAL REQUIREMENTS

The project must:

Compile in Xcode\
Have no warnings\
Use Swift concurrency properly\
Follow iOS best practices\
Contain clean and readable code

Do not skip any files.
