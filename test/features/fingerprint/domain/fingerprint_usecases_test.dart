import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/fingerprint/domain/entities/fingerprint.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/add_fingerprint_usecase.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/delete_fingerprint_usecase.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/get_all_fingerprints_usecase.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/update_fingerprint_usecase.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  late RecordingFingerprintRepository repository;

  final fingerprint = Fingerprint(
    id: 'fp_1',
    title: 'Pulgar',
    fingerprintHash: 'hash1',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    repository = RecordingFingerprintRepository();
  });

  group('Casos de uso de huellas', () {
    test('GetAllFingerprintsUseCase delega en repository.getAll', () async {
      repository.fingerprints = [fingerprint];

      final result = await GetAllFingerprintsUseCase(repository)();

      expect(repository.calls, ['getAll']);
      expect(result, hasLength(1));
      expect(result.single.id, 'fp_1');
    });

    test('AddFingerprintUseCase delega en repository.add', () async {
      await AddFingerprintUseCase(repository)(fingerprint);

      expect(repository.calls, ['add:fp_1']);
      expect(repository.fingerprints, contains(fingerprint));
    });

    test('UpdateFingerprintUseCase delega en repository.update', () async {
      repository.fingerprints = [fingerprint];
      final updated = fingerprint.copyWith(title: 'Nuevo');

      await UpdateFingerprintUseCase(repository)(updated);

      expect(repository.calls, ['update:fp_1']);
      expect(repository.fingerprints.single.title, 'Nuevo');
    });

    test('DeleteFingerprintUseCase delega en repository.delete', () async {
      repository.fingerprints = [fingerprint];

      await DeleteFingerprintUseCase(repository)('fp_1');

      expect(repository.calls, ['delete:fp_1']);
      expect(repository.fingerprints, isEmpty);
    });
  });
}
