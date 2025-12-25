import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:macromate/data/services/food_vision_service.dart';
import 'package:macromate/data/models/ai_prediction.dart';

class PhotoScanScreen extends StatefulWidget {
  const PhotoScanScreen({super.key});

  @override
  State<PhotoScanScreen> createState() => _PhotoScanScreenState();
}

class _PhotoScanScreenState extends State<PhotoScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final FoodVisionService _visionService = FoodVisionService();
  File? _pickedImage;
  List<AIPrediction> _predictions = [];
  bool _scanning = false;
  bool _picking = false;
  bool _modelInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    try {
      await _visionService.init();
      if (mounted) {
        setState(() {
          _modelInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _modelInitialized = false;
          _errorMessage = 'Model not available. Add food101.tflite to assets/models';
        });
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    // Prevent concurrent picker calls
    if (_picking) {
      return;
    }

    setState(() {
      _picking = true;
    });

    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) {
        return;
      }

      if (!mounted) return;

      setState(() {
        _pickedImage = File(image.path);
        _predictions = [];
        _errorMessage = null;
      });

      await _classifyImage(_pickedImage!);
    } on PlatformException catch (e) {
      if (mounted) {
        if (e.message?.contains('already_active') ?? false) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Picker already open. Close it and try again.'),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error picking image: ${e.message}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
        });
      }
    }
  }

  Future<void> _classifyImage(File imageFile) async {
    if (!_modelInitialized || !_visionService.ready) {
      setState(() {
        _errorMessage = 'Model not available. Add food101.tflite to assets/models';
      });
      return;
    }

    setState(() {
      _scanning = true;
      _predictions = [];
      _errorMessage = null;
    });

    try {
      final predictions = await _visionService.classify(imageFile);

      if (!mounted) return;

      if (predictions.isEmpty) {
        setState(() {
          _errorMessage = 'Model not available. Add food101.tflite to assets/models';
          _scanning = false;
        });
        return;
      }

      setState(() {
        _predictions = predictions;
        _scanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Model not available. Add food101.tflite to assets/models';
        _scanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Meal Photo (AI)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_picking || _scanning)
                        ? null
                        : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: (_picking || _scanning)
                        ? null
                        : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_pickedImage != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _pickedImage!,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_scanning) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 16),
            ],
            if (_errorMessage != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (_predictions.isNotEmpty) ...[
              const Text(
                'Top Predictions:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ..._predictions.map((pred) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(pred.label),
                      subtitle: Text('${(pred.confidence * 100).toStringAsFixed(1)}%'),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Selected: ${pred.label}')),
                        );
                      },
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
