import '../entities/document_scan_result.dart';

abstract interface class DocumentScannerRepository {
  Future<void> initialize();
  void startStream(void Function(DocumentScanResult) onResult);
  Future<void> switchCamera();
  int get cameraCount;
  Future<void> dispose();
}
