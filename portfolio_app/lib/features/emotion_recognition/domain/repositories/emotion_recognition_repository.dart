import '../entities/emotion_result.dart';

abstract class EmotionRecognitionRepository {
  Future<void> initialize();
  void startStream(void Function(EmotionResult) onResult);
  Future<void> switchCamera();
  Future<void> dispose();
  bool get isInitialized;
  bool get hasError;
  int get cameraCount;
}
