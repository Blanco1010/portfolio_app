import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/fingerprint/data/models/fingerprint_model.dart';
import 'package:portfolio_app/features/fingerprint/domain/entities/fingerprint.dart';

void main() {
  final createdAt = DateTime(2026, 7, 1, 10, 30);
  final updatedAt = DateTime(2026, 7, 2, 8, 15);

  FingerprintModel buildModel() => FingerprintModel(
        id: 'fp_1',
        title: 'Huella pulgar',
        fingerprintHash: 'abc123',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  group('FingerprintModel', () {
    test('toJson serializa todos los campos', () {
      final json = buildModel().toJson();

      expect(json['id'], 'fp_1');
      expect(json['title'], 'Huella pulgar');
      expect(json['fingerprintHash'], 'abc123');
      expect(json['createdAt'], createdAt.toIso8601String());
      expect(json['updatedAt'], updatedAt.toIso8601String());
    });

    test('fromJson reconstruye el modelo (ida y vuelta)', () {
      final restored = FingerprintModel.fromJson(buildModel().toJson());

      expect(restored.id, 'fp_1');
      expect(restored.title, 'Huella pulgar');
      expect(restored.fingerprintHash, 'abc123');
      expect(restored.createdAt, createdAt);
      expect(restored.updatedAt, updatedAt);
    });

    test('fromEntity copia todos los campos de la entidad', () {
      final entity = Fingerprint(
        id: 'fp_2',
        title: 'Índice',
        fingerprintHash: 'hash2',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final model = FingerprintModel.fromEntity(entity);

      expect(model.id, entity.id);
      expect(model.title, entity.title);
      expect(model.fingerprintHash, entity.fingerprintHash);
      expect(model.createdAt, entity.createdAt);
      expect(model.updatedAt, entity.updatedAt);
    });
  });

  group('Fingerprint.copyWith', () {
    test('reemplaza solo los campos indicados', () {
      final original = buildModel();
      final newDate = DateTime(2026, 7, 9);

      final copy = original.copyWith(title: 'Nuevo título', updatedAt: newDate);

      expect(copy.title, 'Nuevo título');
      expect(copy.updatedAt, newDate);
      expect(copy.id, original.id);
      expect(copy.fingerprintHash, original.fingerprintHash);
      expect(copy.createdAt, original.createdAt);
    });
  });
}
