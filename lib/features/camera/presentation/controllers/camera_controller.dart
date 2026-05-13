import 'package:camera/camera.dart' as camera_pkg;
import 'package:flutter/material.dart';
import '../../domain/entities/document_scan_result.dart';
import '../../domain/repositories/document_scanner_repository.dart';
import '../../data/repositories/document_scanner_repository_impl.dart';

class DocumentScannerController extends ChangeNotifier {
  final DocumentScannerRepository _repository;

  DocumentScannerController(this._repository);

  bool _isInitialized = false;
  bool _hasPermission = true;
  bool _isLoading = true;
  DocumentScanResult _scanResult = DocumentScanResult.idle;

  bool get isInitialized => _isInitialized;
  bool get hasPermission => _hasPermission;
  bool get isLoading => _isLoading;
  bool get canSwitchCamera => _repository.cameraCount >= 2;
  DocumentScanResult get scanResult => _scanResult;

  // Expose raw controller for CameraPreview widget
  camera_pkg.CameraController? get rawController =>
      (_repository as DocumentScannerRepositoryImpl).cameraController;

  Future<void> initialize() async {
    try {
      await _repository.initialize();
      _isInitialized = true;
      _hasPermission = true;
      _repository.startStream((result) {
        _scanResult = result;
        notifyListeners();
      });
    } catch (_) {
      _hasPermission = false;
      _isInitialized = false;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> switchCamera() async {
    // Notify before disposing so CameraPreview unmounts first.
    _isLoading = true;
    notifyListeners();

    await _repository.switchCamera();
    _isInitialized =
        (_repository as DocumentScannerRepositoryImpl).isInitialized;

    if (_isInitialized) {
      _repository.startStream((result) {
        _scanResult = result;
        notifyListeners();
      });
    }
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
