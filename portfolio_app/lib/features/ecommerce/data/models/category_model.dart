import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.emoji,
  });

  factory CategoryModel.fromEntity(Category c) =>
      CategoryModel(id: c.id, name: c.name, emoji: c.emoji);

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'] as String,
    name: json['name'] as String,
    emoji: json['emoji'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'emoji': emoji};
}
