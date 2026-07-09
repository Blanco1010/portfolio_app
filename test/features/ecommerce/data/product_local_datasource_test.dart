import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/ecommerce/data/datasources/product_local_datasource.dart';
import 'package:portfolio_app/features/ecommerce/data/models/category_model.dart';
import 'package:portfolio_app/features/ecommerce/data/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProductLocalDatasourceImpl datasource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    datasource = ProductLocalDatasourceImpl();
  });

  group('ProductLocalDatasourceImpl - productos', () {
    test('la primera llamada siembra los productos por defecto', () async {
      final products = await datasource.getProducts();

      expect(products, hasLength(6));
      expect(products.map((p) => p.id), containsAll(['p1', 'p6']));
    });

    test('los productos sembrados quedan persistidos', () async {
      await datasource.getProducts();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('ecommerce_products'), isNotNull);
    });

    test('saveProducts y getProducts conservan los datos', () async {
      const custom = [
        ProductModel(
          id: 'x1',
          name: 'Producto X',
          description: 'Descripción X',
          price: 10.5,
          categoryId: 'cat_home',
          imageEmoji: '🎁',
        ),
      ];

      await datasource.saveProducts(custom);
      final restored = await datasource.getProducts();

      expect(restored, hasLength(1));
      expect(restored.single.id, 'x1');
      expect(restored.single.price, 10.5);
      expect(restored.single.imageEmoji, '🎁');
    });
  });

  group('ProductLocalDatasourceImpl - categorías', () {
    test('la primera llamada siembra las categorías por defecto', () async {
      final categories = await datasource.getCategories();

      expect(categories, hasLength(5));
      expect(
        categories.map((c) => c.id),
        containsAll(['cat_electronics', 'cat_sports']),
      );
    });

    test('saveCategories y getCategories conservan los datos', () async {
      const custom = [
        CategoryModel(id: 'c_custom', name: 'Juguetes', emoji: '🧸'),
      ];

      await datasource.saveCategories(custom);
      final restored = await datasource.getCategories();

      expect(restored, hasLength(1));
      expect(restored.single.id, 'c_custom');
      expect(restored.single.name, 'Juguetes');
    });
  });
}
