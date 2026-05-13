import '../entities/fingerprint.dart';

/// Abstract contract (Interface Segregation).
/// High-level modules depend on this abstraction, not on concrete storage.
abstract interface class FingerprintRepository {
  Future<List<Fingerprint>> getAll();
  Future<Fingerprint?> getById(String id);
  Future<void> add(Fingerprint fingerprint);
  Future<void> update(Fingerprint fingerprint);
  Future<void> delete(String id);
  Future<void> clear();
}
