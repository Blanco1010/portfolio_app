import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/ecommerce/data/datasources/product_local_datasource.dart';
import 'package:portfolio_app/features/ecommerce/data/models/category_model.dart';
import 'package:portfolio_app/features/ecommerce/data/models/product_model.dart';
import 'package:portfolio_app/features/ecommerce/data/repositories/product_repository_impl.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/category.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/product.dart';

/// Datasource en memoria para aislar el repositorio de SharedPreferences.
class _InMemoryProductDatasource implements ProductLocalDatasource {
  List<ProductModel> products = [];
  List<CategoryModel> categories = [];

  @override
  Future<List<ProductModel>> getProducts() async => List.of(products);

  @override
  Future<void> saveProducts(List<ProductModel> products) async {
    this.products = List.of(products);
  }

  @override
  Future<List<CategoryModel>> getCategories() async => List.of(categories);

  @override
  Future<void> saveCategories(List<CategoryModel> categories) async {
    this.categories = List.of(categories);
  }
}

void main() {
  late _InMemoryProductDatasource datasource;
  late ProductRepositoryImpl repository;

  setUp(() {
    datasource = _InMemoryProductDatasource();
    repository = ProductRepositoryImpl(datasource);
  });

  group('ProductRepositoryImpl - productos', () {
    const product = Product(
      id: 'p1',
      name: 'Laptop',
      description: 'Potente',
      price: 999.0,
      categoryId: 'c1',
    );

    test('addProduct agrega y getProducts lo devuelve', () async {
      await repository.addProduct(product);

      final all = await repository.getProducts();
      expect(all, hasLength(1));
      expect(all.single.name, 'Laptop');
    });

    test('deleteProduct elimina solo el producto indicado', () async {
      await repository.addProduct(product);
      await repository.addProduct(const Product(
        id: 'p2',
        name: 'Mouse',
        description: 'Inalámbrico',
        price: 20.0,
        categoryId: 'c1',
      ));

      await repository.deleteProduct('p1');

      final all = await repository.getProducts();
      expect(all, hasLength(1));
      expect(all.single.id, 'p2');
    });
  });

  group('ProductRepositoryImpl - categorías', () {
    const category = Category(id: 'c1', name: 'Electrónica', emoji: '💻');

    test('addCategory agrega y getCategories la devuelve', () async {
      await repository.addCategory(category);

      final all = await repository.getCategories();
      expect(all, hasLength(1));
      expect(all.single.name, 'Electrónica');
    });

    test('deleteCategory elimina solo la categoría indicada', () async {
      await repository.addCategory(category);
      await repository.addCategory(const Category(
        id: 'c2',
        name: 'Ropa',
        emoji: '👕',
      ));

      await repository.deleteCategory('c1');

      final all = await repository.getCategories();
      expect(all, hasLength(1));
      expect(all.single.id, 'c2');
    });
  });
}
