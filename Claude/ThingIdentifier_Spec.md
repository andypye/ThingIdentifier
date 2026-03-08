# ThingIdentifier -- Project Specification

## Overview

Create a simple iOS application called **ThingIdentifier** that allows
the user to:

1.  Take a photo using the device camera, or
2.  Select an existing photo from the photo library

The app should then use **Apple's CoreML image classification model** to
determine what object is in the image and display the result.

This project is primarily for learning **CoreML and Vision integration**
in iOS.

The UI should be minimal and clean.

------------------------------------------------------------------------

# Technology Requirements

Language: **Swift**

Frameworks: - SwiftUI - CoreML - Vision - PhotosUI - AVFoundation (if
needed for camera)

Minimum iOS version: **iOS 17**

Architecture: - Simple MVVM - Keep the project small and readable -
Avoid unnecessary dependencies

------------------------------------------------------------------------

# Model

Use an **Apple-provided image classification model**, such as:

-   MobileNetV2
-   ResNet50
-   SqueezeNet

The model should be included locally in the project as an `.mlmodel`.

Preferred: **MobileNetV2**

------------------------------------------------------------------------

# Core Features

## 1. Select Image

User can choose an image using:

PhotosPicker (SwiftUI)

## 2. Capture Image

User can take a photo using the camera.

If camera implementation becomes complex, a UIKit wrapper is acceptable.

## 3. Image Classification

After the image is chosen or captured:

1.  Convert the image to `CIImage`
2.  Use `VNCoreMLRequest`
3.  Run classification
4.  Return the top result

Example result:

    Object: Coffee Mug
    Confidence: 92%

Display the top 3 predictions.

------------------------------------------------------------------------

# User Interface

Very simple UI:

Screen layout:

    --------------------------------
    |                              |
    |        Selected Image        |
    |                              |
    --------------------------------

    [ Take Photo ]

    [ Choose Photo ]

    Result:
    Coffee Mug (92%)

    Other guesses:
    Cup (5%)
    Wine Glass (2%)

Requirements:

-   Use SwiftUI
-   Display selected image
-   Display classification results
-   Show loading indicator while processing

------------------------------------------------------------------------

# Folder Structure

    ThingIdentifier/
        ThingIdentifierApp.swift

        Views/
            ContentView.swift
            ImagePreviewView.swift
            ResultView.swift

        ViewModels/
            ImageClassifierViewModel.swift

        Services/
            ImageClassifier.swift

        Models/
            ClassificationResult.swift

        MLModels/
            MobileNetV2.mlmodel

        Assets.xcassets

        Resources/

------------------------------------------------------------------------

# CoreML Service

Create a reusable class:

`ImageClassifier`

Responsibilities:

-   Load CoreML model
-   Perform Vision request
-   Return predictions

Public API:

    func classify(image: UIImage) async throws -> [ClassificationResult]

------------------------------------------------------------------------

# Data Model

    struct ClassificationResult {
        let identifier: String
        let confidence: Float
    }

------------------------------------------------------------------------

# Git Repository Setup

Create a folder called:

    ThingIdentifier

Initialize git:

    git init

Create:

    .gitignore
    README.md

Commit initial project.

------------------------------------------------------------------------

# GitHub

If credentials are available:

1.  Create repo called:

```{=html}
<!-- -->
```
    ThingIdentifier

2.  Push repository:

```{=html}
<!-- -->
```
    git remote add origin <repo-url>
    git branch -M main
    git push -u origin main

------------------------------------------------------------------------

# .gitignore

Use a **standard Swift/Xcode gitignore** including:

    DerivedData/
    .build/
    *.xcworkspace
    xcuserdata/
    .DS_Store

------------------------------------------------------------------------

# README

README should include:

Sections:

-   Overview
-   Features
-   Technologies
-   Screenshots placeholder
-   How it works
-   Running the project

Example snippet:

    ThingIdentifier is a simple iOS app that uses CoreML and Vision
    to identify objects in photos.

    Users can take a photo or select one from their library
    and the app will classify the object using MobileNetV2.

------------------------------------------------------------------------

# Bonus Features (Optional)

If easy to add:

-   Show classification confidence bars
-   Show top 5 results
-   Allow re-run classification
-   Add simple animation when results appear

------------------------------------------------------------------------

# Non Goals

Do NOT include:

-   Backend
-   Cloud services
-   Authentication
-   Complex UI frameworks

Keep the project simple and focused on **CoreML learning**.

------------------------------------------------------------------------

# Success Criteria

The project is successful if:

1.  App launches
2.  User can select or capture image
3.  CoreML classifies image
4.  Results are displayed correctly
5.  Code is clean and readable
6.  Project builds with no warnings
