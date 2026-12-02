import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String iconName;
  final String? imageUrl;
  final int productCount;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    this.imageUrl,
    this.productCount = 0,
    required this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['icon_name'] as String? ?? 'category',
      imageUrl: json['image_url'] as String?,
      productCount: json['product_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon_name': iconName,
    'image_url': imageUrl,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, name, iconName, imageUrl, productCount];
}
