import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/animal_result.dart';
import '../../domain/repositories/animal_recognition_repository.dart';

class AnimalRecognitionRepositoryImpl implements AnimalRecognitionRepository {
  final ImageLabeler _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.5),
  );

  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _cameraInitialized = false;
  bool _cameraError = false;
  bool _isProcessing = false;
  bool _isSwitching = false;

  @override
  bool get isCameraInitialized => _cameraInitialized;
  @override
  bool get cameraError => _cameraError;
  @override
  int get cameraCount => _cameras.length;

  CameraController? get rawController => _cameraController;

  @override
  Future<void> initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      _cameraError = true;
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _cameraError = true;
        return;
      }
      _cameras = cameras;
      final controller = CameraController(
        _cameras[_cameraIndex],
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await controller.initialize();
      _cameraController = controller;
      _cameraInitialized = true;
    } catch (_) {
      _cameraError = true;
    }
  }

  @override
  Future<void> switchCamera() async {
    if (_cameras.length < 2 || _isSwitching) return;
    _isSwitching = true;

    while (_isProcessing) {
      await Future.delayed(const Duration(milliseconds: 50));
    }

    final old = _cameraController;
    _cameraController = null;
    _cameraInitialized = false;

    try {
      if (old != null) {
        if (old.value.isStreamingImages) await old.stopImageStream();
        await old.dispose();
      }
    } catch (_) {}

    _cameraIndex = (_cameraIndex + 1) % _cameras.length;

    try {
      final controller = CameraController(
        _cameras[_cameraIndex],
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await controller.initialize();
      _cameraController = controller;
      _cameraInitialized = true;
    } catch (_) {
      _cameraError = true;
    } finally {
      _isSwitching = false;
    }
  }

  @override
  void startStream(void Function(AnimalResult) onResult) {
    _cameraController?.startImageStream((CameraImage frame) async {
      if (_isProcessing) return;
      _isProcessing = true;
      try {
        final inputImage = _toInputImage(frame);
        if (inputImage == null) return;
        final labels = await _labeler.processImage(inputImage);
        onResult(_classify(labels));
      } finally {
        _isProcessing = false;
      }
    });
  }

  @override
  Future<AnimalResult> classifyFromFile(File imageFile) async {
    final inputImage = InputImage.fromFilePath(imageFile.path);
    final labels = await _labeler.processImage(inputImage);
    return _classify(labels);
  }

  InputImage? _toInputImage(CameraImage frame) {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in frame.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();
      final metadata = InputImageMetadata(
        size: Size(frame.width.toDouble(), frame.height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.nv21,
        bytesPerRow: frame.planes[0].bytesPerRow,
      );
      return InputImage.fromBytes(bytes: bytes, metadata: metadata);
    } catch (_) {
      return null;
    }
  }

  static const _dogKeywords = [
    'dog',
    'canine',
    'puppy',
    'poodle',
    'labrador',
    'retriever',
    'bulldog',
    'shepherd',
    'husky',
    'terrier',
    'dachshund',
    'beagle',
    'corgi',
    'pug',
    'schnauzer',
    'boxer',
    'chihuahua',
    'maltese',
    'spitz',
    'rottweiler',
    'dalmatian',
    'pit bull',
    'greyhound',
  ];

  static const _catKeywords = [
    'cat',
    'feline',
    'kitten',
    'tabby',
    'kitty',
    'tomcat',
    'siamese',
    'persian',
    'bengal',
    'maine coon',
    'ragdoll',
    'sphynx',
    'calico',
  ];

  AnimalResult _classify(List<ImageLabel> labels) {
    double dogConf = 0;
    double catConf = 0;
    String dogLabel = '';
    String catLabel = '';

    for (final label in labels) {
      final text = label.label.toLowerCase();
      if (_dogKeywords.any((k) => text.contains(k)) &&
          label.confidence > dogConf) {
        dogConf = label.confidence;
        dogLabel = label.label;
      }
      if (_catKeywords.any((k) => text.contains(k)) &&
          label.confidence > catConf) {
        catConf = label.confidence;
        catLabel = label.label;
      }
    }

    if (dogConf == 0 && catConf == 0) {
      return const AnimalResult(label: 'No detectado');
    }
    if (dogConf >= catConf) {
      return AnimalResult(
        label: 'Perro',
        sublabel: dogLabel,
        confidence: dogConf,
        isDog: true,
      );
    }
    return AnimalResult(
      label: 'Gato',
      sublabel: catLabel,
      confidence: catConf,
      isCat: true,
    );
  }

  @override
  Future<void> dispose() async {
    await _cameraController?.dispose();
    await _labeler.close();
  }
}
