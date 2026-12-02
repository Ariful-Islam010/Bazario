import 'package:equatable/equatable.dart';
import '../../product/models/product_model.dart';

class CartItemModel extends Equatable {
  final String id;
  final String userId;
  final String productId;
  final int quantity;
  final ProductModel? product;
  final DateTime createdAt;

  const CartItemModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    this.product,
    required this.createdAt,
  });

  double get totalPrice => (product?.effectivePrice ?? 0) * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      productId: json['product_id'] as String,
      quantity: json['quantity'] as int,
      product: json['products'] != null
          ? ProductModel.fromJson(json['products'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  CartItemModel copyWith({int? quantity, ProductModel? product}) {
    return CartItemModel(
      id: id,
      userId: userId,
      productId: productId,
      quantity: quantity ?? this.quantity,
      product: product ?? this.product,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'product_id': productId,
    'quantity': quantity,
    'products': product?.toJson(),
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, productId, quantity];
}
