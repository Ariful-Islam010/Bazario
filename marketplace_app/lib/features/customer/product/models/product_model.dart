import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  final String id;
  final String sellerId;
  final String categoryId;
  final String title;
  final String description;
  final double price;
  final double? discountPrice;
  final int stock;
  final List<String> images;
  final bool isActive;
  final bool isFeatured;
  final double rating;
  final int reviewCount;
  final String? sellerName;
  final String? categoryName;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.sellerId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.stock,
    required this.images,
    this.isActive = true,
    this.isFeatured = false,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.sellerName,
    this.categoryName,
    required this.createdAt,
  });

  bool get isInStock => stock > 0;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  double get effectivePrice => discountPrice ?? price;
  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }

  String get primaryImage => images.isNotEmpty ? images.first : '';

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      categoryId: json['category_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      discountPrice: json['discount_price'] != null
          ? (json['discount_price'] as num).toDouble()
          : null,
      stock: json['stock'] as int,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isActive: json['is_active'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      sellerName: json['profiles']?['full_name'] as String?,
      categoryName: json['categories']?['name'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'seller_id': sellerId,
    'category_id': categoryId,
    'title': title,
    'description': description,
    'price': price,
    'discount_price': discountPrice,
    'stock': stock,
    'images': images,
    'is_active': isActive,
    'is_featured': isFeatured,
    'created_at': createdAt.toIso8601String(),
  };

  ProductModel copyWith({
    String? id,
    String? sellerId,
    String? categoryId,
    String? title,
    String? description,
    double? price,
    double? discountPrice,
    int? stock,
    List<String>? images,
    bool? isActive,
    bool? isFeatured,
    double? rating,
    int? reviewCount,
    String? sellerName,
    String? categoryName,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      sellerId: sellerId ?? this.sellerId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      stock: stock ?? this.stock,
      images: images ?? this.images,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      sellerName: sellerName ?? this.sellerName,
      categoryName: categoryName ?? this.categoryName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    price,
    discountPrice,
    stock,
    isActive,
    isFeatured,
  ];
}
