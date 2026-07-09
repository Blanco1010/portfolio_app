import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/fingerprint/data/datasources/fingerprint_local_datasource.dart';
import 'package:portfolio_app/features/fingerprint/data/models/fingerprint_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FingerprintLocalDatasourceImpl datasource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    datasource = FingerprintLocalDatasourceImpl();
  });

  group('FingerprintLocalDatasourceImpl', () {
    test('getAll devuelve lista vacía cuando no hay datos guardados', () async {
      expect(await datasource.getAll(), isEmpty);
    });

    test('saveAll y getAll conservan los datos (ida y vuelta)', () async {
      final models = [
        FingerprintModel(
          id: 'fp_1',
          title: 'Pulgar',
          fingerprintHash: 'hash1',
          createdAt: DateTime(2026, 1, 1, 12),
          updatedAt: DateTime(2026, 1, 2, 12),
        ),
        FingerprintModel(
          id: 'fp_2',
          title: 'Índice',
          fingerprintHash: 'hash2',
          createdAt: DateTime(2026, 2, 1),
          updatedAt: DateTime(2026, 2, 1),
        ),
      ];

      await datasource.saveAll(models);
      final restored = await datasource.getAll();

      expect(restored, hasLength(2));
      expect(restored[0].id, 'fp_1');
      expect(restored[0].title, 'Pulgar');
      expect(restored[0].createdAt, DateTime(2026, 1, 1, 12));
      expect(restored[1].id, 'fp_2');
      expect(restored[1].fingerprintHash, 'hash2');
    });

    test('saveAll con lista vacía sobrescribe lo existente', () async {
      await datasource.saveAll([
        FingerprintModel(
          id: 'fp_1',
          title: 'Pulgar',
          fingerprintHash: 'hash1',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
      ]);

      await datasource.saveAll([]);

      expect(await datasource.getAll(), isEmpty);
    });
  });
}
