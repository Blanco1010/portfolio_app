import 'dart:ui';

enum EmotionType { feliz, normal, enojado, noFace, scanning }

class EmotionResult {
  final EmotionType emotion;
  final double confidence;
  final Rect? faceRect;

  const EmotionResult({
    required this.emotion,
    this.confidence = 0.0,
    this.faceRect,
  });

  const EmotionResult.scanning()
    : emotion = EmotionType.scanning,
      confidence = 0.0,
      faceRect = null;

  const EmotionResult.noFace()
    : emotion = EmotionType.noFace,
      confidence = 0.0,
      faceRect = null;

  String get label => switch (emotion) {
    EmotionType.feliz => 'Feliz',
    EmotionType.normal => 'Normal',
    EmotionType.enojado => 'Enojado',
    EmotionType.noFace => 'Sin rostro detectado',
    EmotionType.scanning => 'Escaneando...',
  };

  String get emoji => switch (emotion) {
    EmotionType.feliz => '😊',
    EmotionType.normal => '😐',
    EmotionType.enojado => '😠',
    EmotionType.noFace => '🔍',
    EmotionType.scanning => '⏳',
  };

  bool get hasEmotion =>
      emotion != EmotionType.noFace && emotion != EmotionType.scanning;
}
