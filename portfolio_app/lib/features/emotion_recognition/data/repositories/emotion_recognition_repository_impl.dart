import 'dart:developer';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/emotion_result.dart';
import '../../domain/repositories/emotion_recognition_repository.dart';

class EmotionRecognitionRepositoryImpl implements EmotionRecognitionRepository {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _initialized = false;
  bool _hasError = false;
  bool _isProcessing = false;
  bool _isSwitching = false;

  // Rolling buffer to smooth smilingProbability across frames
  final List<double> _smilingBuffer = [];
  static const int _bufferSize = 10;

  double _smoothSmiling(double current) {
    _smilingBuffer.add(current);
    if (_smilingBuffer.length > _bufferSize) _smilingBuffer.removeAt(0);
    return _smilingBuffer.reduce((a, b) => a + b) / _smilingBuffer.length;
  }

  CameraController? get cameraController => _cameraController;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get hasError => _hasError;

  @override
  int get cameraCount => _cameras.length;

  @override
  Future<void> initialize() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      _hasError = true;
      throw Exception('Camera permission denied');
    }
    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      _hasError = true;
      throw Exception('No cameras available');
    }
    // Prefer front camera for facial recognition
    final frontIndex = _cameras.indexWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
    );
    _cameraIndex = frontIndex >= 0 ? frontIndex : 0;

    _cameraController = CameraController(
      _cameras[_cameraIndex],
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );
    await _cameraController!.initialize();
    _initialized = true;
  }

  @override
  void startStream(void Function(EmotionResult) onResult) {
    _cameraController?.startImageStream((CameraImage frame) async {
      if (_isProcessing || _isSwitching) return;
      _isProcessing = true;
      try {
        final inputImage = _toInputImage(frame);
        if (inputImage == null) {
          onResult(const EmotionResult.noFace());
          return;
        }
        final faces = await _faceDetector.processImage(inputImage);
        if (faces.isEmpty) {
          onResult(const EmotionResult.noFace());
        } else {
          final face = faces.reduce(
            (a, b) => a.boundingBox.width > b.boundingBox.width ? a : b,
          );
          onResult(_classify(face));
        }
      } catch (e) {
        log('Face detection error: $e');
      } finally {
        _isProcessing = false;
      }
    });
  }

  InputImage? _toInputImage(CameraImage frame) {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in frame.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();
      final rotation = _rotationFromSensorOrientation(
        _cameras[_cameraIndex].sensorOrientation,
      );
      final metadata = InputImageMetadata(
        size: Size(frame.width.toDouble(), frame.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: frame.planes[0].bytesPerRow,
      );
      return InputImage.fromBytes(bytes: bytes, metadata: metadata);
    } catch (e) {
      log('InputImage error: $e');
      return null;
    }
  }

  InputImageRotation _rotationFromSensorOrientation(int sensorOrientation) {
    return switch (sensorOrientation) {
      90 => InputImageRotation.rotation90deg,
      180 => InputImageRotation.rotation180deg,
      270 => InputImageRotation.rotation270deg,
      _ => InputImageRotation.rotation0deg,
    };
  }

  EmotionResult _classify(Face face) {
    final rawSmiling = face.smilingProbability ?? 0.5;
    final smiling = _smoothSmiling(rawSmiling);
    final leftEye = face.leftEyeOpenProbability ?? 1.0;
    final rightEye = face.rightEyeOpenProbability ?? 1.0;
    final eyeAvg = (leftEye + rightEye) / 2;
    final pitch = face.headEulerAngleX ?? 0.0; // negative = head tilted down

    // ── Feliz: sonrisa clara (promedio sostenido) ───────────────────
    if (smiling > 0.60) {
      return EmotionResult(
        emotion: EmotionType.feliz,
        confidence: smiling,
        faceRect: face.boundingBox,
      );
    }

    // ── Enojado: promedio de sonrisa muy bajo + ojos bien abiertos ──
    // El buffer evita que un frame neutral con smiling=0.05 lo active
    if (smiling < 0.08 && eyeAvg >= 0.60 && pitch > -6.0) {
      final conf =
          ((0.08 - smiling) / 0.08 * 0.6 + (eyeAvg - 0.60) / 0.40 * 0.4).clamp(
            0.5,
            1.0,
          );
      return EmotionResult(
        emotion: EmotionType.enojado,
        confidence: conf,
        faceRect: face.boundingBox,
      );
    }

    // ── Normal: todo lo demás ───────────────────────────────────────
    final conf = (0.6 + smiling / 0.60 * 0.35).clamp(0.6, 0.95);
    return EmotionResult(
      emotion: EmotionType.normal,
      confidence: conf,
      faceRect: face.boundingBox,
    );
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
    _initialized = false;

    try {
      if (old != null) {
        if (old.value.isStreamingImages) await old.stopImageStream();
        await old.dispose();
      }
    } catch (_) {}

    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    _smilingBuffer.clear();

    try {
      final controller = CameraController(
        _cameras[_cameraIndex],
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );
      await controller.initialize();
      _cameraController = controller;
      _initialized = true;
    } catch (_) {
      _hasError = true;
    } finally {
      _isSwitching = false;
    }
  }

  @override
  Future<void> dispose() async {
    await _cameraController?.dispose();
    await _faceDetector.close();
  }
}
