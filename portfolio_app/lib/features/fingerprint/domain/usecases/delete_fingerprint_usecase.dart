import '../repositories/fingerprint_repository.dart';

class DeleteFingerprintUseCase {
  final FingerprintRepository _repository;

  const DeleteFingerprintUseCase(this._repository);

  Future<void> call(String id) => _repository.delete(id);
}
