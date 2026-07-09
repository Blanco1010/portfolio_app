import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_app/features/ecommerce/data/models/category_model.dart';
import 'package:portfolio_app/features/ecommerce/data/models/product_model.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/category.dart';
import 'package:portfolio_app/features/ecommerce/domain/entities/product.dart';

void main() {
  group('ProductModel', () {
    const model = ProductModel(
      id: 'p1',
      name: 'Laptop',
      description: 'Laptop potente',
      price: 999.99,
      categoryId: 'cat_electronics',
      imageEmoji: '💻',
    );

    test('toJson y fromJson conservan todos los campos', () {
      final restored = ProductModel.fromJson(model.toJson());

      expect(restored.id, 'p1');
      expect(restored.name, 'Laptop');
      expect(restored.description, 'Laptop potente');
      expect(restored.price, 999.99);
      expect(restored.categoryId, 'cat_electronics');
      expect(restored.imageEmoji, '💻');
    });

    test('fromJson acepta precios enteros (num) y los convierte a double', () {
      final restored = ProductModel.fromJson({
        'id': 'p2',
        'name': 'Camiseta',
        'description': 'Algodón',
        'price': 25, // int, no double
        'categoryId': 'cat_clothing',
      });

      expect(restored.price, 25.0);
    });

    test('fromJson usa el emoji por defecto cuando falta en el JSON', () {
      final restored = ProductModel.fromJson({
        'id': 'p3',
        'name': 'Pizza',
        'description': 'Artesanal',
        'price': 15.0,
        'categoryId': 'cat_food',
      });

      expect(restored.imageEmoji, '📦');
    });

    test('fromEntity copia todos los campos', () {
      const entity = Product(
        id: 'p4',
        name: 'Lámpara',
        description: 'LED',
        price: 35.0,
        categoryId: 'cat_home',
        imageEmoji: '💡',
      );

      final fromEntity = ProductModel.fromEntity(entity);

      expect(fromEntity.id, entity.id);
      expect(fromEntity.name, entity.name);
      expect(fromEntity.description, entity.description);
      expect(fromEntity.price, entity.price);
      expect(fromEntity.categoryId, entity.categoryId);
      expect(fromEntity.imageEmoji, entity.imageEmoji);
    });
  });

  group('CategoryModel', () {
    test('toJson y fromJson conservan todos los campos', () {
      const model = CategoryModel(id: 'c1', name: 'Ropa', emoji: '👕');

      final restored = CategoryModel.fromJson(model.toJson());

      expect(restored.id, 'c1');
      expect(restored.name, 'Ropa');
      expect(restored.emoji, '👕');
    });

    test('fromEntity copia todos los campos', () {
      const entity = Category(id: 'c2', name: 'Hogar', emoji: '🏠');

      final fromEntity = CategoryModel.fromEntity(entity);

      expect(fromEntity.id, entity.id);
      expect(fromEntity.name, entity.name);
      expect(fromEntity.emoji, entity.emoji);
    });
  });
}
