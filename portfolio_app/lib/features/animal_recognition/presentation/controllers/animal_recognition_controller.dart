import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/animal_result.dart';
import '../../domain/repositories/animal_recognition_repository.dart';
import '../../data/repositories/animal_recognition_repository_impl.dart';
import 'package:camera/camera.dart';

class AnimalRecognitionController extends ChangeNotifier {
  final AnimalRecognitionRepository _repository;

  AnimalRecognitionController(this._repository);

  int _selectedMode = 0; // 0 = camera, 1 = gallery
  AnimalResult _cameraResult = const AnimalResult.idle();
  AnimalResult _galleryResult = const AnimalResult.idle();
  File? _galleryImage;
  bool _isInitializing = true;

  int get selectedMode => _selectedMode;
  AnimalResult get cameraResult => _cameraResult;
  AnimalResult get galleryResult => _galleryResult;
  File? get galleryImage => _galleryImage;
  bool get isInitializing => _isInitializing;
  bool get isCameraInitialized => _repository.isCameraInitialized;
  bool get cameraError => _repository.cameraError;
  bool get canSwitchCamera => _repository.cameraCount >= 2;

  CameraController? get rawController =>
      (_repository as AnimalRecognitionRepositoryImpl).rawController;

  Future<void> initialize() async {
    await _repository.initCamera();
    _isInitializing = false;
    if (_repository.isCameraInitialized) {
      _repository.startStream((result) {
        if (_selectedMode == 0) {
          _cameraResult = result;
          notifyListeners();
        }
      });
    }
    notifyListeners();
  }

  void setMode(int mode) {
    _selectedMode = mode;
    notifyListeners();
  }

  Future<void> switchCamera() async {
    // Notify BEFORE disposing so CameraPreview unmounts before the old
    // controller is disposed (prevents "Disposed CameraController" exception).
    _isInitializing = true;
    notifyListeners();

    await _repository.switchCamera();
    _isInitializing = false;

    if (_repository.isCameraInitialized) {
      _repository.startStream((result) {
        if (_selectedMode == 0) {
          _cameraResult = result;
          notifyListeners();
        }
      });
    }
    notifyListeners();
  }

  Future<void> classifyFromGallery(File imageFile) async {
    _galleryImage = imageFile;
    _galleryResult = const AnimalResult.analyzing();
    notifyListeners();

    try {
      _galleryResult = await _repository.classifyFromFile(imageFile);
    } catch (_) {
      _galleryResult = const AnimalResult(label: 'Error al analizar');
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
