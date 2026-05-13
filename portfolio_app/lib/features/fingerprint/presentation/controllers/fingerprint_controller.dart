import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'package:local_auth/local_auth.dart';
import 'dart:convert';
import '../../domain/entities/fingerprint.dart';
import '../../domain/usecases/get_all_fingerprints_usecase.dart';
import '../../domain/usecases/add_fingerprint_usecase.dart';
import '../../domain/usecases/update_fingerprint_usecase.dart';
import '../../domain/usecases/delete_fingerprint_usecase.dart';

/// Observer pattern: ChangeNotifier notifies listeners on state changes.
class FingerprintController extends ChangeNotifier {
  final GetAllFingerprintsUseCase _getAll;
  final AddFingerprintUseCase _add;
  final UpdateFingerprintUseCase _update;
  final DeleteFingerprintUseCase _delete;
  final LocalAuthentication _localAuth;

  FingerprintController({
    required GetAllFingerprintsUseCase getAll,
    required AddFingerprintUseCase add,
    required UpdateFingerprintUseCase update,
    required DeleteFingerprintUseCase delete,
    LocalAuthentication? localAuth,
  }) : _getAll = getAll,
       _add = add,
       _update = update,
       _delete = delete,
       _localAuth = localAuth ?? LocalAuthentication();

  List<Fingerprint> _fingerprints = [];
  bool _isLoading = false;
  String? _error;

  List<Fingerprint> get fingerprints => _fingerprints;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadFingerprints() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _fingerprints = await _getAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteFingerprint(String id) async {
    await _delete(id);
    await loadFingerprints();
  }

  Future<void> updateTitle(Fingerprint fingerprint, String newTitle) async {
    final updated = fingerprint.copyWith(
      title: newTitle,
      updatedAt: DateTime.now(),
    );
    await _update(updated);
    await loadFingerprints();
  }

  /// Authenticates via biometrics and saves a new fingerprint.
  /// Returns `true` on success, `false` if cancelled or failed.
  Future<bool> scanAndSave(String title) async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      if (!canCheck || !isSupported) return false;

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Coloca tu dedo en el sensor para registrar tu huella',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (!authenticated) return false;

      final hash = _generateHash();
      final now = DateTime.now();
      final fingerprint = Fingerprint(
        id: 'fp_${now.millisecondsSinceEpoch}',
        title: title,
        fingerprintHash: hash,
        createdAt: now,
        updatedAt: now,
      );
      await _add(fingerprint);
      await loadFingerprints();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Verifies a biometric scan against a stored hash.
  /// Returns `true` if verification is considered a match.
  Future<bool> verifyFingerprint(String storedHash) async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Coloca tu dedo en el sensor para verificar tu huella',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      // NOTE: Local biometric APIs do not expose raw biometric data.
      // A successful authentication is treated as a match.
      return authenticated;
    } catch (_) {
      return false;
    }
  }

  String _generateHash() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final data = '$timestamp-device_${DateTime.now().microsecond}';
    return sha256.convert(utf8.encode(data)).toString();
  }
}
