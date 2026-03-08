# ML Models

This folder is where you place the CoreML model files.

## Required Models

### 1. MobileNetV2.mlmodel (Image Classification)
- Download from Apple's CoreML Models page: https://developer.apple.com/machine-learning/models/
- Or from Apple's GitHub: https://ml-models.apple.com/MobileNetV2_ImageClassifier_1_0.mlmodel

### 2. YOLOv3Tiny.mlmodel (Object Detection)
- Download from Apple's CoreML Models page: https://developer.apple.com/machine-learning/models/
- Look for "YOLOv3Tiny" in the Object Detection section.

## After Downloading

1. Drag both `.mlmodel` files into this `MLModels/` group in Xcode.
2. Make sure "Add to target: ThingIdentifier" is checked.
3. Xcode will automatically compile them to `.mlmodelc` format.
4. Build and run the app.
