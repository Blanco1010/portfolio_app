class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String categoryId;
  final String imageEmoji;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    this.imageEmoji = '📦',
  });
}
