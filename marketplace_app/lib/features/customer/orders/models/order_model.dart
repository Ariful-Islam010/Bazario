import 'package:equatable/equatable.dart';

class OrderModel extends Equatable {
  final String id;
  final String userId;
  final String? customerName;
  final double totalAmount;
  final double? subtotal;
  final double? deliveryFee;
  final String shippingAddress;
  final String phone;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final List<OrderItemModel> items;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    this.customerName,
    required this.totalAmount,
    this.subtotal,
    this.deliveryFee,
    required this.shippingAddress,
    required this.phone,
    required this.paymentMethod,
    this.paymentStatus = 'pending',
    required this.orderStatus,
    this.items = const [],
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? 'guest',
      customerName: json['customer_name'] as String?,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble(),
      shippingAddress: json['shipping_address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? 'cash_on_delivery',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      orderStatus: json['order_status'] as String? ?? 'pending',
      items: (json['order_items'] as List<dynamic>?)
              ?.map(
                (e) => OrderItemModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'customer_name': customerName,
    'total_amount': totalAmount,
    'subtotal': subtotal,
    'delivery_fee': deliveryFee,
    'shipping_address': shippingAddress,
    'phone': phone,
    'payment_method': paymentMethod,
    'payment_status': paymentStatus,
    'order_status': orderStatus,
    'order_items': items.map((i) => i.toJson()).toList(),
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [id, orderStatus, totalAmount];
}

class OrderItemModel extends Equatable {
  final String id;
  final String orderId;
  final String productId;
  final String sellerId;
  final int quantity;
  final double priceAtPurchase;
  final String itemStatus;
  final String? productTitle;
  final String? productImage;
  final String? shippingAddress;
  final String? phone;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.sellerId,
    required this.quantity,
    required this.priceAtPurchase,
    required this.itemStatus,
    this.productTitle,
    this.productImage,
    this.shippingAddress,
    this.phone,
  });

  double get subtotal => priceAtPurchase * quantity;
  double get price => priceAtPurchase;
  double get totalPrice => subtotal;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final prod = json['products'] as Map<String, dynamic>?;
    final ord = json['orders'] as Map<String, dynamic>?;
    final prodImages = prod?['images'] as List?;

    return OrderItemModel(
      id: json['id'] as String? ?? '',
      orderId: json['order_id'] as String? ?? '',
      productId: json['product_id'] as String? ?? '',
      sellerId: json['seller_id'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      priceAtPurchase: (json['price_at_purchase'] as num?)?.toDouble() ?? 0.0,
      itemStatus: json['item_status'] as String? ?? 'pending',
      productTitle: json['product_title'] as String? ?? prod?['title'] as String?,
      productImage: json['product_image'] as String? ??
          (prodImages != null && prodImages.isNotEmpty ? prodImages[0] as String : null),
      shippingAddress: ord?['shipping_address'] as String?,
      phone: ord?['phone'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'order_id': orderId,
    'product_id': productId,
    'seller_id': sellerId,
    'quantity': quantity,
    'price_at_purchase': priceAtPurchase,
    'item_status': itemStatus,
    'product_title': productTitle,
    'product_image': productImage,
    'shipping_address': shippingAddress,
    'phone': phone,
  };

  @override
  List<Object?> get props => [id, itemStatus, shippingAddress];
}

class AddressModel extends Equatable {
  final String id;
  final String userId;
  final String fullName;
  final String phone;
  final String addressLine;
  final String area;
  final String city;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.phone,
    required this.addressLine,
    required this.area,
    required this.city,
    this.isDefault = false,
  });

  String get fullAddress => '$addressLine, $area, $city';

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      addressLine: json['address_line'] as String,
      area: json['area'] as String,
      city: json['city'] as String,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'full_name': fullName,
    'phone': phone,
    'address_line': addressLine,
    'area': area,
    'city': city,
    'is_default': isDefault,
  };

  @override
  List<Object?> get props => [id, addressLine, isDefault];
}
