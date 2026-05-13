import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.categoryId,
    super.imageEmoji,
  });

  factory ProductModel.fromEntity(Product p) => ProductModel(
    id: p.id,
    name: p.name,
    description: p.description,
    price: p.price,
    categoryId: p.categoryId,
    imageEmoji: p.imageEmoji,
  );

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    price: (json['price'] as num).toDouble(),
    categoryId: json['categoryId'] as String,
    imageEmoji: json['imageEmoji'] as String? ?? '📦',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'categoryId': categoryId,
    'imageEmoji': imageEmoji,
  };
}
