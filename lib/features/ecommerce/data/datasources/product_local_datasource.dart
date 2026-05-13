import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

abstract interface class ProductLocalDatasource {
  Future<List<ProductModel>> getProducts();
  Future<void> saveProducts(List<ProductModel> products);
  Future<List<CategoryModel>> getCategories();
  Future<void> saveCategories(List<CategoryModel> categories);
}

class ProductLocalDatasourceImpl implements ProductLocalDatasource {
  static const _productsKey = 'ecommerce_products';
  static const _categoriesKey = 'ecommerce_categories';

  static const _defaultCategories = [
    CategoryModel(id: 'cat_electronics', name: 'Electrónica', emoji: '💻'),
    CategoryModel(id: 'cat_clothing', name: 'Ropa', emoji: '👕'),
    CategoryModel(id: 'cat_food', name: 'Alimentos', emoji: '🍕'),
    CategoryModel(id: 'cat_home', name: 'Hogar', emoji: '🏠'),
    CategoryModel(id: 'cat_sports', name: 'Deportes', emoji: '⚽'),
  ];

  static const _defaultProducts = [
    ProductModel(
      id: 'p1',
      name: 'Laptop Pro',
      description: 'Laptop de alto rendimiento',
      price: 1200.0,
      categoryId: 'cat_electronics',
      imageEmoji: '💻',
    ),
    ProductModel(
      id: 'p2',
      name: 'Auriculares BT',
      description: 'Auriculares bluetooth inalámbricos',
      price: 89.0,
      categoryId: 'cat_electronics',
      imageEmoji: '🎧',
    ),
    ProductModel(
      id: 'p3',
      name: 'Camiseta Básica',
      description: 'Camiseta 100% algodón',
      price: 25.0,
      categoryId: 'cat_clothing',
      imageEmoji: '👕',
    ),
    ProductModel(
      id: 'p4',
      name: 'Zapatillas Running',
      description: 'Zapatillas para correr',
      price: 75.0,
      categoryId: 'cat_sports',
      imageEmoji: '👟',
    ),
    ProductModel(
      id: 'p5',
      name: 'Pizza Especial',
      description: 'Pizza artesanal de ingredientes especiales',
      price: 15.0,
      categoryId: 'cat_food',
      imageEmoji: '🍕',
    ),
    ProductModel(
      id: 'p6',
      name: 'Lámpara LED',
      description: 'Lámpara LED inteligente',
      price: 35.0,
      categoryId: 'cat_home',
      imageEmoji: '💡',
    ),
  ];

  @override
  Future<List<ProductModel>> getProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_productsKey);
    if (json == null) {
      await saveProducts(List.from(_defaultProducts));
      return List.from(_defaultProducts);
    }
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveProducts(List<ProductModel> products) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _productsKey,
      jsonEncode(products.map((p) => p.toJson()).toList()),
    );
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_categoriesKey);
    if (json == null) {
      await saveCategories(List.from(_defaultCategories));
      return List.from(_defaultCategories);
    }
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveCategories(List<CategoryModel> categories) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _categoriesKey,
      jsonEncode(categories.map((c) => c.toJson()).toList()),
    );
  }
}
