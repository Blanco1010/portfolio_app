import '../entities/category.dart';
import '../repositories/product_repository.dart';

class AddCategoryUseCase {
  final ProductRepository _repository;
  const AddCategoryUseCase(this._repository);
  Future<void> call(Category category) => _repository.addCategory(category);
}
