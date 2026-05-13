import '../entities/fingerprint.dart';
import '../repositories/fingerprint_repository.dart';

class GetAllFingerprintsUseCase {
  final FingerprintRepository _repository;

  const GetAllFingerprintsUseCase(this._repository);

  Future<List<Fingerprint>> call() => _repository.getAll();
}
