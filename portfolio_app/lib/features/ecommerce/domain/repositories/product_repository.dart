import '../entities/product.dart';
import '../entities/category.dart';

abstract interface class ProductRepository {
  Future<List<Product>> getProducts();
  Future<void> addProduct(Product product);
  Future<void> deleteProduct(String id);
  Future<List<Category>> getCategories();
  Future<void> addCategory(Category category);
  Future<void> deleteCategory(String id);
}
