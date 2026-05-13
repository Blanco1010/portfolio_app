import 'package:flutter/material.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/add_product_usecase.dart';
import '../../domain/usecases/delete_product_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/add_category_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';

class EcommerceController extends ChangeNotifier {
  final GetProductsUseCase _getProducts;
  final AddProductUseCase _addProduct;
  final DeleteProductUseCase _deleteProduct;
  final GetCategoriesUseCase _getCategories;
  final AddCategoryUseCase _addCategory;
  final DeleteCategoryUseCase _deleteCategory;

  List<Product> _products = [];
  List<Category> _categories = [];
  final Map<String, int> _cart = {};
  String? _selectedCategoryId;
  bool _isLoading = false;

  EcommerceController({
    required GetProductsUseCase getProducts,
    required AddProductUseCase addProduct,
    required DeleteProductUseCase deleteProduct,
    required GetCategoriesUseCase getCategories,
    required AddCategoryUseCase addCategory,
    required DeleteCategoryUseCase deleteCategory,
  }) : _getProducts = getProducts,
       _addProduct = addProduct,
       _deleteProduct = deleteProduct,
       _getCategories = getCategories,
       _addCategory = addCategory,
       _deleteCategory = deleteCategory;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  Map<String, int> get cart => Map.unmodifiable(_cart);
  String? get selectedCategoryId => _selectedCategoryId;
  bool get isLoading => _isLoading;

  List<Product> get filteredProducts {
    if (_selectedCategoryId == null) return _products;
    return _products.where((p) => p.categoryId == _selectedCategoryId).toList();
  }

  List<CartItem> get cartItems {
    final items = <CartItem>[];
    for (final entry in _cart.entries) {
      final matches = _products.where((p) => p.id == entry.key);
      if (matches.isNotEmpty) {
        items.add(CartItem(product: matches.first, quantity: entry.value));
      }
    }
    return items;
  }

  double get cartTotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  int get cartCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    _categories = await _getCategories();
    _products = await _getProducts();
    _isLoading = false;
    notifyListeners();
  }

  void selectCategory(String? id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  void addToCart(Product product) {
    _cart[product.id] = (_cart[product.id] ?? 0) + 1;
    notifyListeners();
  }

  void increaseQuantity(String productId) {
    if (_cart.containsKey(productId)) {
      _cart[productId] = _cart[productId]! + 1;
      notifyListeners();
    }
  }

  void decreaseQuantity(String productId) {
    if (_cart.containsKey(productId)) {
      if (_cart[productId]! > 1) {
        _cart[productId] = _cart[productId]! - 1;
      } else {
        _cart.remove(productId);
      }
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> addNewProduct({
    required String name,
    required String description,
    required double price,
    required String categoryId,
    required String emoji,
  }) async {
    final product = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      price: price,
      categoryId: categoryId,
      imageEmoji: emoji,
    );
    await _addProduct(product);
    await loadData();
  }

  Future<void> deleteProduct(String id) async {
    await _deleteProduct(id);
    _cart.remove(id);
    await loadData();
  }

  Future<void> addNewCategory({
    required String name,
    required String emoji,
  }) async {
    final category = Category(
      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      emoji: emoji,
    );
    await _addCategory(category);
    await loadData();
  }

  Future<void> deleteCategory(String id) async {
    await _deleteCategory(id);
    if (_selectedCategoryId == id) _selectedCategoryId = null;
    await loadData();
  }

  Category? getCategoryById(String id) {
    final matches = _categories.where((c) => c.id == id);
    return matches.isNotEmpty ? matches.first : null;
  }
}
