import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/animal_recognition/domain/entities/animal_result.dart';
import 'package:portfolio_app/features/camera/domain/entities/document_scan_result.dart';
import 'package:portfolio_app/features/emotion_recognition/domain/entities/emotion_result.dart';

void main() {
  group('DocumentScanResult', () {
    test('idle no es documento y tiene calidad cero', () {
      expect(DocumentScanResult.idle.isDocument, isFalse);
      expect(DocumentScanResult.idle.quality, 0);
      expect(DocumentScanResult.idle.message, isNotEmpty);
    });
  });

  group('AnimalResult', () {
    test('idle no tiene resultado ni está analizando', () {
      const result = AnimalResult.idle();

      expect(result.hasResult, isFalse);
      expect(result.isAnalyzing, isFalse);
      expect(result.isDog, isFalse);
      expect(result.isCat, isFalse);
    });

    test('analyzing no cuenta como resultado', () {
      const result = AnimalResult.analyzing();

      expect(result.isAnalyzing, isTrue);
      expect(result.hasResult, isFalse);
    });

    test('un resultado con etiqueta y sin análisis en curso es válido', () {
      const result = AnimalResult(
        label: 'Perro',
        sublabel: 'Labrador',
        confidence: 0.9,
        isDog: true,
      );

      expect(result.hasResult, isTrue);
      expect(result.isDog, isTrue);
      expect(result.isCat, isFalse);
    });
  });

  group('EmotionResult', () {
    test('scanning y noFace no cuentan como emoción', () {
      expect(const EmotionResult.scanning().hasEmotion, isFalse);
      expect(const EmotionResult.noFace().hasEmotion, isFalse);
    });

    test('feliz, normal y enojado cuentan como emoción', () {
      for (final emotion in [
        EmotionType.feliz,
        EmotionType.normal,
        EmotionType.enojado,
      ]) {
        expect(
          EmotionResult(emotion: emotion, confidence: 0.8).hasEmotion,
          isTrue,
          reason: 'La emoción $emotion debería contar como emoción',
        );
      }
    });

    test('cada emoción tiene etiqueta y emoji propios', () {
      const feliz = EmotionResult(emotion: EmotionType.feliz);
      const enojado = EmotionResult(emotion: EmotionType.enojado);

      expect(feliz.label, 'Feliz');
      expect(feliz.emoji, '😊');
      expect(enojado.label, 'Enojado');
      expect(enojado.emoji, '😠');
    });
  });
}
