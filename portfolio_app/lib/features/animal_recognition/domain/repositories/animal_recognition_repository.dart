import 'dart:io';
import '../entities/animal_result.dart';

abstract interface class AnimalRecognitionRepository {
  Future<void> initCamera();
  Future<void> switchCamera();
  void startStream(void Function(AnimalResult) onResult);
  Future<AnimalResult> classifyFromFile(File imageFile);
  Future<void> dispose();
  bool get isCameraInitialized;
  bool get cameraError;
  int get cameraCount;
}
