import '../repositories/product_repository.dart';

class DeleteCategoryUseCase {
  final ProductRepository _repository;
  const DeleteCategoryUseCase(this._repository);
  Future<void> call(String id) => _repository.deleteCategory(id);
}
