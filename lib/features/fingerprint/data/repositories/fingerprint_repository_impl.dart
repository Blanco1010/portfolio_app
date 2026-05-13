import '../../domain/entities/fingerprint.dart';
import '../../domain/repositories/fingerprint_repository.dart';
import '../datasources/fingerprint_local_datasource.dart';
import '../models/fingerprint_model.dart';

/// Concrete implementation — Dependency Inversion applied:
/// depends on [FingerprintLocalDatasource] abstraction, not on SharedPreferences directly.
class FingerprintRepositoryImpl implements FingerprintRepository {
  final FingerprintLocalDatasource _datasource;

  const FingerprintRepositoryImpl(this._datasource);

  @override
  Future<List<Fingerprint>> getAll() => _datasource.getAll();

  @override
  Future<Fingerprint?> getById(String id) async {
    final all = await _datasource.getAll();
    try {
      return all.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> add(Fingerprint fingerprint) async {
    final all = await _datasource.getAll();
    all.add(FingerprintModel.fromEntity(fingerprint));
    await _datasource.saveAll(all);
  }

  @override
  Future<void> update(Fingerprint fingerprint) async {
    final all = await _datasource.getAll();
    final index = all.indexWhere((f) => f.id == fingerprint.id);
    if (index != -1) {
      all[index] = FingerprintModel.fromEntity(fingerprint);
      await _datasource.saveAll(all);
    }
  }

  @override
  Future<void> delete(String id) async {
    final all = await _datasource.getAll();
    all.removeWhere((f) => f.id == id);
    await _datasource.saveAll(all);
  }

  @override
  Future<void> clear() async {
    await _datasource.saveAll([]);
  }
}
