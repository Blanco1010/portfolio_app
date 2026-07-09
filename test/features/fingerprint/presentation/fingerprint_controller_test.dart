import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/fingerprint/data/repositories/fingerprint_repository_impl.dart';
import 'package:portfolio_app/features/fingerprint/domain/entities/fingerprint.dart';
import 'package:portfolio_app/features/fingerprint/domain/repositories/fingerprint_repository.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/add_fingerprint_usecase.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/delete_fingerprint_usecase.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/get_all_fingerprints_usecase.dart';
import 'package:portfolio_app/features/fingerprint/domain/usecases/update_fingerprint_usecase.dart';
import 'package:portfolio_app/features/fingerprint/presentation/controllers/fingerprint_controller.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  late FingerprintRepository repository;
  late FakeLocalAuthentication localAuth;
  late FingerprintController controller;

  FingerprintController buildController() => FingerprintController(
        getAll: GetAllFingerprintsUseCase(repository),
        add: AddFingerprintUseCase(repository),
        update: UpdateFingerprintUseCase(repository),
        delete: DeleteFingerprintUseCase(repository),
        localAuth: localAuth,
      );

  setUp(() {
    repository = FingerprintRepositoryImpl(InMemoryFingerprintDatasource());
    localAuth = FakeLocalAuthentication();
    controller = buildController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('loadFingerprints', () {
    test('carga las huellas del repositorio y apaga isLoading', () async {
      await repository.add(Fingerprint(
        id: 'fp_1',
        title: 'Pulgar',
        fingerprintHash: 'hash1',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ));

      await controller.loadFingerprints();

      expect(controller.isLoading, isFalse);
      expect(controller.fingerprints, hasLength(1));
      expect(controller.fingerprints.single.title, 'Pulgar');
    });

    test('notifica a los listeners al cargar', () async {
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.loadFingerprints();

      // Una notificación al iniciar la carga y otra al terminar.
      expect(notifications, 2);
    });
  });

  group('scanAndSave', () {
    test('autenticación exitosa guarda la huella y devuelve true', () async {
      final result = await controller.scanAndSave('Mi huella');

      expect(result, isTrue);
      expect(localAuth.authenticateCalls, 1);
      expect(controller.fingerprints, hasLength(1));

      final saved = controller.fingerprints.single;
      expect(saved.title, 'Mi huella');
      expect(saved.id, startsWith('fp_'));
      // Hash SHA-256 en hexadecimal: 64 caracteres.
      expect(saved.fingerprintHash, hasLength(64));
    });

    test('devuelve false sin guardar cuando el dispositivo no soporta biometría',
        () async {
      localAuth.canCheck = false;

      final result = await controller.scanAndSave('Mi huella');

      expect(result, isFalse);
      expect(localAuth.authenticateCalls, 0);
      expect(await repository.getAll(), isEmpty);
    });

    test('devuelve false sin guardar cuando isDeviceSupported es false',
        () async {
      localAuth.deviceSupported = false;

      final result = await controller.scanAndSave('Mi huella');

      expect(result, isFalse);
      expect(await repository.getAll(), isEmpty);
    });

    test('devuelve false sin guardar cuando la autenticación falla', () async {
      localAuth.authResult = false;

      final result = await controller.scanAndSave('Mi huella');

      expect(result, isFalse);
      expect(await repository.getAll(), isEmpty);
    });

    test('devuelve false cuando el sensor lanza una excepción', () async {
      localAuth.throwOnAuthenticate = true;

      final result = await controller.scanAndSave('Mi huella');

      expect(result, isFalse);
      expect(await repository.getAll(), isEmpty);
    });
  });

  group('verifyFingerprint', () {
    test('devuelve true cuando la autenticación es exitosa', () async {
      expect(await controller.verifyFingerprint('hash'), isTrue);
    });

    test('devuelve false cuando la autenticación falla', () async {
      localAuth.authResult = false;

      expect(await controller.verifyFingerprint('hash'), isFalse);
    });

    test('devuelve false cuando el sensor lanza una excepción', () async {
      localAuth.throwOnAuthenticate = true;

      expect(await controller.verifyFingerprint('hash'), isFalse);
    });
  });

  group('updateTitle', () {
    test('actualiza el título y la fecha de modificación', () async {
      final createdAt = DateTime(2026, 1, 1);
      final original = Fingerprint(
        id: 'fp_1',
        title: 'Original',
        fingerprintHash: 'hash1',
        createdAt: createdAt,
        updatedAt: createdAt,
      );
      await repository.add(original);
      await controller.loadFingerprints();

      await controller.updateTitle(original, 'Renombrada');

      final updated = controller.fingerprints.single;
      expect(updated.title, 'Renombrada');
      expect(updated.createdAt, createdAt);
      expect(updated.updatedAt.isAfter(createdAt), isTrue);
    });
  });

  group('deleteFingerprint', () {
    test('elimina la huella y recarga la lista', () async {
      await repository.add(Fingerprint(
        id: 'fp_1',
        title: 'Pulgar',
        fingerprintHash: 'hash1',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ));
      await controller.loadFingerprints();
      expect(controller.fingerprints, hasLength(1));

      await controller.deleteFingerprint('fp_1');

      expect(controller.fingerprints, isEmpty);
      expect(await repository.getAll(), isEmpty);
    });
  });
}
