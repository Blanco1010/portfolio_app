import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/cart_item.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/product.dart';

void main() {
  const product = Product(
    id: 'p1',
    name: 'Auriculares',
    description: 'Bluetooth',
    price: 89.5,
    categoryId: 'c1',
  );

  group('CartItem', () {
    test('totalPrice multiplica precio por cantidad', () {
      const item = CartItem(product: product, quantity: 3);

      expect(item.totalPrice, closeTo(268.5, 0.001));
    });

    test('copyWith cambia la cantidad conservando el producto', () {
      const item = CartItem(product: product, quantity: 1);

      final copy = item.copyWith(quantity: 5);

      expect(copy.quantity, 5);
      expect(copy.product, same(product));
    });

    test('copyWith sin argumentos conserva la cantidad', () {
      const item = CartItem(product: product, quantity: 2);

      expect(item.copyWith().quantity, 2);
    });
  });
}
