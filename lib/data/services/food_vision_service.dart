import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:macromate/data/models/ai_prediction.dart';

class FoodVisionService {
  static const String _modelPath = 'assets/models/food101.tflite';
  static const String _labelsPath = 'assets/labels/food101_labels.txt';

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _initialized = false;
  int _inputHeight = 224; // Default
  int _inputWidth = 224; // Default

  bool get ready => _initialized && _interpreter != null;

  Future<void> init() async {
    try {
      // Load labels
      try {
        final labelsData = await rootBundle.loadString(_labelsPath);
        _labels = labelsData.split('\n').where((line) => line.trim().isNotEmpty).toList();
      } catch (e) {
        debugPrint('Error loading labels: $e');
        _labels = []; // Empty labels
      }

      // Load model
      try {
        // Use fromAsset for better compatibility if not excluded from compression
        _interpreter = await Interpreter.fromAsset(_modelPath);
      } catch (e) {
        debugPrint('Error loading model asset directly: $e');
        // Fallback or just fail gracefully
        _initialized = false;
        return;
      }

      // Read input tensor shape
      try {
        final inputTensor = _interpreter!.getInputTensor(0);
        final inputShape = inputTensor.shape;
        // Expected shape: [1, height, width, 3] or [1, 3, height, width]
        // Usually [1, 224, 224, 3] for NHWC
        if (inputShape.length >= 3) {
           // Heuristic to find dimensions
           // If shape is [1, 224, 224, 3], then 1 and 2 are H/W
           if (inputShape.length == 4) {
             _inputHeight = inputShape[1];
             _inputWidth = inputShape[2];
           }
        }
      } catch (e) {
        debugPrint('Error reading tensor shape, using defaults: $e');
      }

      // Verify output tensor exists
      if (_interpreter!.getOutputTensors().isNotEmpty) {
         _initialized = true;
      }
      
    } catch (e) {
      debugPrint('Failed to initialize FoodVisionService: $e');
      _initialized = false;
    }
  }

  Future<List<AIPrediction>> classify(File imageFile) async {
    if (!ready) {
      return [];
    }

    try {
      // Read and decode image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      
      if (image == null) {
        return [];
      }

      // Preprocess image: resize to model input size
      final resizedImage = img.copyResize(
        image,
        width: _inputWidth,
        height: _inputHeight,
        interpolation: img.Interpolation.linear,
      );

      // Convert to float32 array and normalize to [0, 1]
      // Input shape: [1, height, width, 3]
      // We start with a flat buffer and reshape later if needed, but
      // tflite_flutter can take dynamic interactions.
      // However, creating a strictly typed multi-dimensional list is safer for structure.
      
      // OPTIMIZED approach: structure directly matching [1, H, W, 3]
      final input = <List<List<List<double>>>>[]; // Batch
      final batch = <List<List<double>>>[]; // Height
      
      for (int y = 0; y < _inputHeight; y++) {
        final row = <List<double>>[]; // Width
        for (int x = 0; x < _inputWidth; x++) {
          final pixel = resizedImage.getPixel(x, y);
           // img lib v3.3.0 uses int pixels
          final r = (pixel >> 16) & 0xFF;
          final g = (pixel >> 8) & 0xFF;
          final b = pixel & 0xFF;
          
          // Normalize [0, 1] as requested
          row.add([r / 255.0, g / 255.0, b / 255.0]);
        }
        batch.add(row);
      }
      input.add(batch);

      // Prepare output: [1, num_labels]
      final outputTensor = _interpreter!.getOutputTensor(0);
      final outputShape = outputTensor.shape; 
      // outputShape should be [1, num_classes]
      
      final numClasses = outputShape.last; 
      // If we don't know numClasses from shape, fallback to labels length
      final outputSize = numClasses > 0 ? numClasses : _labels.length;
      
      final output = <List<double>>[
        List.filled(outputSize, 0.0)
      ];

      // Run inference
      _interpreter!.run(input, output);

      // Extract predictions
      final predictions = <AIPrediction>[];
      final outputList = output[0];
      
      // Use min of output length and labels length to avoid index error
      final count = outputList.length < _labels.length ? outputList.length : _labels.length;

      for (int i = 0; i < count; i++) {
        final confidence = outputList[i];
        if (confidence > 0.01) { // Filter very low confidence
          predictions.add(AIPrediction(
            label: _labels[i],
            confidence: confidence.clamp(0.0, 1.0),
          ));
        }
      }

      // Sort by confidence descending and return top 3
      predictions.sort((a, b) => b.confidence.compareTo(a.confidence));
      return predictions.take(3).toList();
    } catch (e) {
      debugPrint('Classify error: $e');
      return [];
    }
  }
}
