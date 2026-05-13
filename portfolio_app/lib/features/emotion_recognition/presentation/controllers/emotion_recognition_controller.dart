import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/emotion_result.dart';
import '../../domain/repositories/emotion_recognition_repository.dart';
import '../../data/repositories/emotion_recognition_repository_impl.dart';

class EmotionRecognitionController extends ChangeNotifier {
  final EmotionRecognitionRepository _repository;

  EmotionRecognitionController(this._repository);

  bool _isInitializing = true;
  EmotionResult _result = const EmotionResult.scanning();

  bool get isInitializing => _isInitializing;
  bool get isInitialized => _repository.isInitialized;
  bool get hasError => _repository.hasError;
  bool get canSwitchCamera => _repository.cameraCount >= 2;
  EmotionResult get result => _result;

  CameraController? get rawController =>
      (_repository as EmotionRecognitionRepositoryImpl).cameraController;

  Future<void> initialize() async {
    try {
      await _repository.initialize();
      _repository.startStream((result) {
        _result = result;
        notifyListeners();
      });
    } catch (_) {
      // Error already flagged in repository
    }
    _isInitializing = false;
    notifyListeners();
  }

  Future<void> switchCamera() async {
    _isInitializing = true;
    notifyListeners();

    await _repository.switchCamera();
    _isInitializing = false;

    if (_repository.isInitialized) {
      _repository.startStream((result) {
        _result = result;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
