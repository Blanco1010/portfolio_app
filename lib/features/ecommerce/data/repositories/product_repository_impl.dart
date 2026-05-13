import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDatasource _datasource;

  const ProductRepositoryImpl(this._datasource);

  @override
  Future<List<Product>> getProducts() => _datasource.getProducts();

  @override
  Future<void> addProduct(Product product) async {
    final products = await _datasource.getProducts();
    products.add(ProductModel.fromEntity(product));
    await _datasource.saveProducts(products);
  }

  @override
  Future<void> deleteProduct(String id) async {
    final products = await _datasource.getProducts();
    products.removeWhere((p) => p.id == id);
    await _datasource.saveProducts(products);
  }

  @override
  Future<List<Category>> getCategories() => _datasource.getCategories();

  @override
  Future<void> addCategory(Category category) async {
    final categories = await _datasource.getCategories();
    categories.add(CategoryModel.fromEntity(category));
    await _datasource.saveCategories(categories);
  }

  @override
  Future<void> deleteCategory(String id) async {
    final categories = await _datasource.getCategories();
    categories.removeWhere((c) => c.id == id);
    await _datasource.saveCategories(categories);
  }
}
