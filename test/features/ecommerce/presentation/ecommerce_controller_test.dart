import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/category.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/product.dart';
import 'package:portfolio_app/features/ecommerce/domain/usecases/add_category_usecase.dart';
import 'package:portfolio_app/features/ecommerce/domain/usecases/add_product_usecase.dart';
import 'package:portfolio_app/features/ecommerce/domain/usecases/delete_category_usecase.dart';
import 'package:portfolio_app/features/ecommerce/domain/usecases/delete_product_usecase.dart';
import 'package:portfolio_app/features/ecommerce/domain/usecases/get_categories_usecase.dart';
import 'package:portfolio_app/features/ecommerce/domain/usecases/get_products_usecase.dart';
import 'package:portfolio_app/features/ecommerce/presentation/controllers/ecommerce_controller.dart';

import '../../../helpers/test_fakes.dart';

void main() {
  const laptop = Product(
    id: 'p1',
    name: 'Laptop',
    description: 'Potente',
    price: 1000.0,
    categoryId: 'c1',
  );
  const shirt = Product(
    id: 'p2',
    name: 'Camiseta',
    description: 'Algodón',
    price: 25.0,
    categoryId: 'c2',
  );
  const electronics = Category(id: 'c1', name: 'Electrónica', emoji: '💻');
  const clothing = Category(id: 'c2', name: 'Ropa', emoji: '👕');

  late FakeProductRepository repository;
  late EcommerceController controller;

  EcommerceController buildController() => EcommerceController(
        getProducts: GetProductsUseCase(repository),
        addProduct: AddProductUseCase(repository),
        deleteProduct: DeleteProductUseCase(repository),
        getCategories: GetCategoriesUseCase(repository),
        addCategory: AddCategoryUseCase(repository),
        deleteCategory: DeleteCategoryUseCase(repository),
      );

  setUp(() {
    repository = FakeProductRepository(
      products: [laptop, shirt],
      categories: [electronics, clothing],
    );
    controller = buildController();
  });

  group('loadData', () {
    test('carga productos y categorías y apaga isLoading', () async {
      await controller.loadData();

      expect(controller.isLoading, isFalse);
      expect(controller.products, hasLength(2));
      expect(controller.categories, hasLength(2));
    });
  });

  group('filtrado por categoría', () {
    test('sin categoría seleccionada devuelve todos los productos', () async {
      await controller.loadData();

      expect(controller.filteredProducts, hasLength(2));
    });

    test('con categoría seleccionada filtra los productos', () async {
      await controller.loadData();

      controller.selectCategory('c1');

      expect(controller.selectedCategoryId, 'c1');
      expect(controller.filteredProducts, hasLength(1));
      expect(controller.filteredProducts.single.id, 'p1');
    });

    test('seleccionar null vuelve a mostrar todos', () async {
      await controller.loadData();
      controller.selectCategory('c1');

      controller.selectCategory(null);

      expect(controller.filteredProducts, hasLength(2));
    });
  });

  group('carrito', () {
    test('addToCart agrega y acumula cantidades', () async {
      await controller.loadData();

      controller.addToCart(laptop);
      controller.addToCart(laptop);
      controller.addToCart(shirt);

      expect(controller.cartCount, 3);
      expect(controller.cart['p1'], 2);
      expect(controller.cart['p2'], 1);
    });

    test('cartTotal suma precio por cantidad', () async {
      await controller.loadData();

      controller.addToCart(laptop); // 1000
      controller.addToCart(laptop); // 2000
      controller.addToCart(shirt); // 2025

      expect(controller.cartTotal, closeTo(2025.0, 0.001));
    });

    test('increaseQuantity solo afecta productos ya en el carrito', () async {
      await controller.loadData();
      controller.addToCart(laptop);

      controller.increaseQuantity('p1');
      controller.increaseQuantity('inexistente');

      expect(controller.cart['p1'], 2);
      expect(controller.cart.containsKey('inexistente'), isFalse);
    });

    test('decreaseQuantity resta y elimina al llegar a cero', () async {
      await controller.loadData();
      controller.addToCart(laptop);
      controller.addToCart(laptop);

      controller.decreaseQuantity('p1');
      expect(controller.cart['p1'], 1);

      controller.decreaseQuantity('p1');
      expect(controller.cart.containsKey('p1'), isFalse);
      expect(controller.cartCount, 0);
    });

    test('removeFromCart elimina el producto completo', () async {
      await controller.loadData();
      controller.addToCart(laptop);
      controller.addToCart(laptop);

      controller.removeFromCart('p1');

      expect(controller.cartCount, 0);
    });

    test('clearCart vacía el carrito', () async {
      await controller.loadData();
      controller.addToCart(laptop);
      controller.addToCart(shirt);

      controller.clearCart();

      expect(controller.cartCount, 0);
      expect(controller.cartItems, isEmpty);
    });

    test('cartItems omite ids que ya no existen en el catálogo', () async {
      await controller.loadData();
      const ghost = Product(
        id: 'fantasma',
        name: 'Fantasma',
        description: 'No está en el catálogo',
        price: 99.0,
        categoryId: 'c1',
      );

      controller.addToCart(ghost);

      // El mapa del carrito lo cuenta, pero cartItems lo omite
      // porque el producto no existe en la lista cargada.
      expect(controller.cartCount, 1);
      expect(controller.cartItems, isEmpty);
      expect(controller.cartTotal, 0.0);
    });

    test('el getter cart es inmutable', () async {
      await controller.loadData();

      expect(() => controller.cart['p1'] = 5, throwsUnsupportedError);
    });
  });

  group('administración de productos', () {
    test('addNewProduct persiste el producto y recarga la lista', () async {
      await controller.loadData();

      await controller.addNewProduct(
        name: 'Monitor',
        description: '27 pulgadas',
        price: 300.0,
        categoryId: 'c1',
        emoji: '🖥️',
      );

      expect(controller.products, hasLength(3));
      final added = controller.products.firstWhere((p) => p.name == 'Monitor');
      expect(added.id, isNotEmpty);
      expect(added.price, 300.0);
      expect(added.imageEmoji, '🖥️');
      expect(repository.products, hasLength(3));
    });

    test('deleteProduct elimina del catálogo y del carrito', () async {
      await controller.loadData();
      controller.addToCart(laptop);

      await controller.deleteProduct('p1');

      expect(controller.products.map((p) => p.id), isNot(contains('p1')));
      expect(controller.cartCount, 0);
    });
  });

  group('administración de categorías', () {
    test('addNewCategory persiste la categoría con id generado', () async {
      await controller.loadData();

      await controller.addNewCategory(name: 'Juguetes', emoji: '🧸');

      expect(controller.categories, hasLength(3));
      final added =
          controller.categories.firstWhere((c) => c.name == 'Juguetes');
      expect(added.id, startsWith('cat_'));
    });

    test('deleteCategory limpia la selección si estaba seleccionada',
        () async {
      await controller.loadData();
      controller.selectCategory('c1');

      await controller.deleteCategory('c1');

      expect(controller.selectedCategoryId, isNull);
      expect(controller.categories.map((c) => c.id), isNot(contains('c1')));
    });

    test('deleteCategory conserva la selección si era otra categoría',
        () async {
      await controller.loadData();
      controller.selectCategory('c2');

      await controller.deleteCategory('c1');

      expect(controller.selectedCategoryId, 'c2');
    });

    test('getCategoryById devuelve la categoría o null', () async {
      await controller.loadData();

      expect(controller.getCategoryById('c1')?.name, 'Electrónica');
      expect(controller.getCategoryById('inexistente'), isNull);
    });
  });
}
