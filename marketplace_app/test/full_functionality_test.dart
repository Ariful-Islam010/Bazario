import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:marketplace_app/core/constants/mock_data.dart';
import 'package:marketplace_app/features/customer/orders/models/order_model.dart' hide AddressModel;
import 'package:marketplace_app/features/customer/cart/providers/cart_provider.dart';
import 'package:marketplace_app/features/customer/profile/screens/address_screen.dart';
import 'package:marketplace_app/features/customer/wishlist/providers/wishlist_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Full App Functionality Test Suite', () {
    test('1. Mock Data & Product Model Verification', () {
      expect(MockData.products.isNotEmpty, true);
      expect(MockData.categories.isNotEmpty, true);
      final product = MockData.products.first;
      expect(product.id.isNotEmpty, true);
      expect(product.price > 0, true);
      expect(product.title.isNotEmpty, true);
    });

    test('2. Cart Provider - Add Product, Update Quantity & Calculations', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final cartNotifier = container.read(cartProvider.notifier);
      final testProduct = MockData.products.first;
      final effectivePrice = testProduct.discountPrice ?? testProduct.price;

      // Initial items
      var items = container.read(cartProvider).value ?? [];
      expect(items.isEmpty, true);

      // Add product to cart with full ProductModel
      await cartNotifier.addToCart(testProduct.id, product: testProduct);

      items = container.read(cartProvider).value ?? [];
      expect(items.length, 1);
      expect(items.first.product?.id, testProduct.id);
      expect(items.first.quantity, 1);
      expect(container.read(cartTotalProvider), effectivePrice);

      // Add same product again -> quantity should increment to 2
      await cartNotifier.addToCart(testProduct.id, product: testProduct);
      items = container.read(cartProvider).value ?? [];
      expect(items.first.quantity, 2);
      expect(container.read(cartTotalProvider), effectivePrice * 2);

      // Update quantity to 3
      await cartNotifier.updateQuantity(testProduct.id, 3);
      items = container.read(cartProvider).value ?? [];
      expect(items.first.quantity, 3);
      expect(container.read(cartTotalProvider), effectivePrice * 3);

      // Remove item
      await cartNotifier.removeItem(testProduct.id);
      items = container.read(cartProvider).value ?? [];
      expect(items.isEmpty, true);
      expect(container.read(cartTotalProvider), 0.0);
    });

    test('3. Address Management - Add, Set Default, and Delete', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final addressNotifier = container.read(userAddressesProvider.notifier);
      
      // Wait for initial mock addresses to load
      await Future.delayed(const Duration(milliseconds: 50));
      var addresses = container.read(userAddressesProvider).value ?? [];
      final initialCount = addresses.length;

      // Add new address
      final newAddress = AddressModel(
        id: 'addr-new-test-99',
        fullName: 'Test User',
        phone: '01700000000',
        addressLine: 'House 12, Road 4',
        area: 'Dhanmondi',
        city: 'Dhaka',
        isDefault: false,
      );
      await addressNotifier.addAddress(newAddress);

      addresses = container.read(userAddressesProvider).value ?? [];
      expect(addresses.length, initialCount + 1);
      expect(addresses.any((a) => a.id == 'addr-new-test-99'), true);

      // Set as default
      await addressNotifier.setDefaultAddress(newAddress.id);
      addresses = container.read(userAddressesProvider).value ?? [];
      final updatedDefault = addresses.firstWhere((a) => a.id == newAddress.id);
      expect(updatedDefault.isDefault, true);

      // Delete address
      await addressNotifier.deleteAddress(newAddress.id);
      addresses = container.read(userAddressesProvider).value ?? [];
      expect(addresses.length, initialCount);
      expect(addresses.any((a) => a.id == 'addr-new-test-99'), false);
    });

    test('4. Order Model & Status Lifecycle (including Cancelled)', () {
      final order = OrderModel(
        id: 'ord-test-01',
        userId: 'usr-test-1',
        shippingAddress: 'Mirpur, Dhaka',
        phone: '01800000000',
        paymentMethod: 'cod',
        orderStatus: 'pending',
        totalAmount: 560,
        createdAt: DateTime.now(),
        items: [
          OrderItemModel(
            id: 'item-1',
            orderId: 'ord-test-01',
            productId: MockData.products.first.id,
            sellerId: 'sel-1',
            productTitle: MockData.products.first.title,
            productImage: MockData.products.first.images.first,
            priceAtPurchase: MockData.products.first.price,
            quantity: 1,
            itemStatus: 'pending',
          ),
        ],
      );

      expect(order.orderStatus, 'pending');
      expect(order.totalAmount, 560.0);

      // Cancel order transition
      final cancelledOrder = OrderModel(
        id: order.id,
        userId: order.userId,
        shippingAddress: order.shippingAddress,
        phone: order.phone,
        paymentMethod: order.paymentMethod,
        orderStatus: 'cancelled',
        totalAmount: order.totalAmount,
        createdAt: order.createdAt,
        items: order.items,
      );
      expect(cancelledOrder.orderStatus, 'cancelled');
    });

    test('5. Product Model Stock & Discount Calculation', () {
      final product = MockData.products.first;
      expect(product.stock >= 0, true);
      expect(product.isInStock, product.stock > 0);
      if (product.discountPrice != null) {
        expect(product.discountPercent, isNotNull);
        expect(product.discountPercent > 0, true);
      }
    });

    test('6. Wishlist Provider - Add, Check, Remove & Toggle', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final wishlistNotifier = container.read(wishlistProvider.notifier);
      final testProduct = MockData.products.first;

      // Initially empty
      expect(container.read(isWishlistedProvider(testProduct.id)), false);
      expect(container.read(wishlistProvider).isEmpty, true);

      // Toggle -> adds product
      await wishlistNotifier.toggleWishlist(testProduct);
      expect(container.read(isWishlistedProvider(testProduct.id)), true);
      expect(container.read(wishlistProvider).length, 1);
      expect(container.read(wishlistProvider).first.id, testProduct.id);

      // Toggle again -> removes product
      await wishlistNotifier.toggleWishlist(testProduct);
      expect(container.read(isWishlistedProvider(testProduct.id)), false);
      expect(container.read(wishlistProvider).isEmpty, true);

      // Explicit addToWishlist & removeFromWishlist
      await wishlistNotifier.addToWishlist(testProduct);
      expect(container.read(isWishlistedProvider(testProduct.id)), true);

      await wishlistNotifier.removeFromWishlist(testProduct.id);
      expect(container.read(isWishlistedProvider(testProduct.id)), false);
    });
  });
}
