import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/fingerprint/data/repositories/fingerprint_repository_impl.dart';
import 'package:portfolio_app/features/fingerprint/domain/entities/fingerprint.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  late InMemoryFingerprintDatasource datasource;
  late FingerprintRepositoryImpl repository;

  Fingerprint buildFingerprint(String id, {String title = 'Huella'}) =>
      Fingerprint(
        id: id,
        title: title,
        fingerprintHash: 'hash_$id',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

  setUp(() {
    datasource = InMemoryFingerprintDatasource();
    repository = FingerprintRepositoryImpl(datasource);
  });

  group('FingerprintRepositoryImpl', () {
    test('add persiste la huella y getAll la devuelve', () async {
      await repository.add(buildFingerprint('fp_1'));

      final all = await repository.getAll();
      expect(all, hasLength(1));
      expect(all.single.id, 'fp_1');
    });

    test('getById devuelve la huella cuando existe', () async {
      await repository.add(buildFingerprint('fp_1'));
      await repository.add(buildFingerprint('fp_2'));

      final found = await repository.getById('fp_2');

      expect(found, isNotNull);
      expect(found!.id, 'fp_2');
    });

    test('getById devuelve null cuando no existe', () async {
      await repository.add(buildFingerprint('fp_1'));

      expect(await repository.getById('inexistente'), isNull);
    });

    test('update reemplaza la huella con el mismo id', () async {
      await repository.add(buildFingerprint('fp_1', title: 'Original'));

      await repository
          .update(buildFingerprint('fp_1', title: 'Actualizada'));

      final all = await repository.getAll();
      expect(all, hasLength(1));
      expect(all.single.title, 'Actualizada');
    });

    test('update ignora ids inexistentes sin alterar los datos', () async {
      await repository.add(buildFingerprint('fp_1', title: 'Original'));

      await repository.update(buildFingerprint('fp_9', title: 'Fantasma'));

      final all = await repository.getAll();
      expect(all, hasLength(1));
      expect(all.single.title, 'Original');
    });

    test('delete elimina solo la huella indicada', () async {
      await repository.add(buildFingerprint('fp_1'));
      await repository.add(buildFingerprint('fp_2'));

      await repository.delete('fp_1');

      final all = await repository.getAll();
      expect(all, hasLength(1));
      expect(all.single.id, 'fp_2');
    });

    test('clear elimina todas las huellas', () async {
      await repository.add(buildFingerprint('fp_1'));
      await repository.add(buildFingerprint('fp_2'));

      await repository.clear();

      expect(await repository.getAll(), isEmpty);
    });
  });
}
