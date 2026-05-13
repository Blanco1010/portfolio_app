import '../entities/fingerprint.dart';
import '../repositories/fingerprint_repository.dart';

class AddFingerprintUseCase {
  final FingerprintRepository _repository;

  const AddFingerprintUseCase(this._repository);

  Future<void> call(Fingerprint fingerprint) => _repository.add(fingerprint);
}
