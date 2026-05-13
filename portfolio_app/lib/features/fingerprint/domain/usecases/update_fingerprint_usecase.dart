import '../entities/fingerprint.dart';
import '../repositories/fingerprint_repository.dart';

class UpdateFingerprintUseCase {
  final FingerprintRepository _repository;

  const UpdateFingerprintUseCase(this._repository);

  Future<void> call(Fingerprint fingerprint) => _repository.update(fingerprint);
}
