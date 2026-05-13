import 'dart:developer';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/entities/document_scan_result.dart';
import '../../domain/repositories/document_scanner_repository.dart';

class DocumentScannerRepositoryImpl implements DocumentScannerRepository {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  final TextRecognizer _textRecognizer = TextRecognizer();
  bool _isProcessing = false;
  bool _isSwitching = false;
  bool _initialized = false;

  static const List<String> _keywords = [
    'CEDULA',
    'IDENTIDAD',
    'IDENTIFICATION',
    'ID',
    'NOMBRE',
    'NAME',
    'APELLIDO',
    'FECHA',
    'DATE',
    'NACIMIENTO',
    'BIRTH',
    'SEXO',
    'SEX',
    'NACIONALIDAD',
    'NATIONALITY',
    'DOCUMENTO',
    'DOCUMENT',
    'REPÚBLICA',
    'REPUBLIC',
  ];

  CameraController? get cameraController => _cameraController;
  bool get isInitialized => _initialized;

  @override
  int get cameraCount => _cameras.length;

  @override
  Future<void> initialize() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      throw Exception('Camera permission denied');
    }
    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      throw Exception('No cameras available');
    }
    _cameraController = CameraController(
      _cameras[_cameraIndex],
      ResolutionPreset.max,
      enableAudio: false,
    );
    await _cameraController!.initialize();
    _initialized = true;
  }

  @override
  void startStream(void Function(DocumentScanResult) onResult) {
    _cameraController?.startImageStream((CameraImage image) async {
      if (_isProcessing) return;
      _isProcessing = true;
      try {
        final result = await _analyzeImage(image);
        onResult(result);
      } catch (e) {
        log('Camera stream error: $e');
      } finally {
        _isProcessing = false;
      }
    });
  }

  Future<DocumentScanResult> _analyzeImage(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final metadata = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        bytesPerRow: image.planes[0].bytesPerRow,
        format: InputImageFormat.nv21,
        rotation: InputImageRotation.rotation0deg,
      );

      final inputImage = InputImage.fromBytes(bytes: bytes, metadata: metadata);
      final recognized = await _textRecognizer.processImage(inputImage);
      return _classify(recognized);
    } catch (e) {
      log('Text recognition error: $e');
      return DocumentScanResult.idle;
    }
  }

  DocumentScanResult _classify(RecognizedText recognized) {
    final text = recognized.text.toUpperCase();
    int quality = 0;

    if (text.length < 30) {
      return const DocumentScanResult(
        isDocument: false,
        quality: 0,
        message: 'Acerque más el documento',
      );
    }

    final lines = recognized.blocks
        .expand((b) => b.lines)
        .where((l) => l.text.trim().isNotEmpty)
        .toList();

    if (lines.length < 3) {
      return const DocumentScanResult(
        isDocument: false,
        quality: 0,
        message: 'Documento incompleto',
      );
    }
    quality += 20;

    if (RegExp(r'\d{4,}').hasMatch(text)) quality += 30;

    int keywordMatches = _keywords.where((k) => text.contains(k)).length;
    if (keywordMatches >= 1) quality += 25;
    if (keywordMatches >= 2) quality += 25;
    if (recognized.blocks.length >= 2) quality += 10;

    final String message;
    if (quality >= 80) {
      message = 'Cédula Detectada';
    } else if (quality >= 50) {
      message = 'Posible documento detectado';
    } else if (quality >= 30) {
      message = 'Alinee mejor el documento';
    } else {
      message = 'Coloque una cédula';
    }

    return DocumentScanResult(
      isDocument: quality >= 70,
      quality: quality,
      message: message,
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

    try {
      final controller = CameraController(
        _cameras[_cameraIndex],
        ResolutionPreset.max,
        enableAudio: false,
      );
      await controller.initialize();
      _cameraController = controller;
      _initialized = true;
    } catch (_) {
      _initialized = false;
    } finally {
      _isSwitching = false;
    }
  }

  @override
  Future<void> dispose() async {
    await _cameraController?.dispose();
    await _textRecognizer.close();
  }
}
