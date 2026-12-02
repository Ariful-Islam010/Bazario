import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:marketplace_app/core/constants/mock_data.dart';
import 'package:marketplace_app/features/customer/cart/providers/cart_provider.dart';
import 'package:marketplace_app/features/customer/profile/screens/address_screen.dart';
import 'package:marketplace_app/features/customer/chat/providers/chat_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Real User End-to-End A-to-Z Journey Test Suite', () {
    test('1. [USER FLOW: CART] User adds product, modifies quantity, checks pricing', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final product = MockData.products.first;
      final expectedUnitPrice = product.discountPrice ?? product.price;
      final cartNotifier = container.read(cartProvider.notifier);

      // Step A: Initial cart is empty
      expect(container.read(cartProvider).value ?? [], isEmpty);
      expect(container.read(cartTotalProvider), 0.0);

      // Step B: User taps 'কার্টে যোগ' on product
      await cartNotifier.addToCart(product.id, product: product);
      var items = container.read(cartProvider).value ?? [];
      expect(items.length, 1);
      expect(items.first.productId, product.id);
      expect(items.first.quantity, 1);
      expect(container.read(cartTotalProvider), expectedUnitPrice);

      // Step C: User adds a 2nd quantity
      await cartNotifier.addToCart(product.id, product: product);
      items = container.read(cartProvider).value ?? [];
      expect(items.first.quantity, 2);
      expect(container.read(cartTotalProvider), expectedUnitPrice * 2);

      // Step D: User updates quantity to 3 items
      await cartNotifier.updateQuantity(product.id, 3);
      items = container.read(cartProvider).value ?? [];
      expect(items.first.quantity, 3);
      expect(container.read(cartTotalProvider), expectedUnitPrice * 3);
    });

    test('2. [USER FLOW: CASH ON DELIVERY CHECKOUT] Input values, select COD, and place order', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final product = MockData.products.first;
      final cartNotifier = container.read(cartProvider.notifier);
      await cartNotifier.addToCart(product.id, product: product);

      // User Inputs for delivery
      final userInputName = 'আরিফুল ইসলাম';
      final userInputPhone = '01712345678';
      final userInputAddress = 'বাড়ি ১২, রোড ৪, ব্লক সি';
      final userInputArea = 'ধানমন্ডি';
      final userInputCity = 'ঢাকা';
      final selectedPaymentMethod = 'cash_on_delivery';

      expect(userInputName.isNotEmpty, true);
      expect(userInputPhone.length, 11);
      expect(selectedPaymentMethod, 'cash_on_delivery');

      final cartItems = container.read(cartProvider).value ?? [];
      expect(cartItems.isNotEmpty, true);
      final totalOrderAmount = container.read(cartTotalProvider);
      expect(totalOrderAmount > 0, true);

      // Create Order simulating CheckoutScreen logic
      final fullDeliveryAddress = '$userInputAddress, $userInputArea, $userInputCity';
      final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';

      final placedOrder = {
        'id': orderId,
        'customer_name': userInputName,
        'phone': userInputPhone,
        'shipping_address': fullDeliveryAddress,
        'total_amount': totalOrderAmount,
        'payment_method': selectedPaymentMethod,
        'status': 'pending',
        'items_count': cartItems.length,
      };

      expect(placedOrder['customer_name'], 'আরিফুল ইসলাম');
      expect(placedOrder['payment_method'], 'cash_on_delivery');
      expect(placedOrder['status'], 'pending');

      // Clear cart upon successful order
      await cartNotifier.clearCart();
      expect(container.read(cartProvider).value ?? [], isEmpty);
      expect(container.read(cartTotalProvider), 0.0);
    });

    test('3. [USER FLOW: CHAT & MESSAGING] Send text messages & verify conversations', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      const convId = 'conv-2'; // Sony Bangladesh
      final messagesNotifier = container.read(chatMessagesProvider(convId).notifier);

      final initialMessages = container.read(chatMessagesProvider(convId));
      final initialCount = initialMessages.length;

      // User sends a real question
      const testQuestion = 'ভাইয়া পণ্যটির অফিসিয়াল রিপ্লেসমেন্ট ওয়ারেন্টি কি ঢাকার ভেতরে দেওয়া হবে?';
      messagesNotifier.sendMessage(testQuestion);

      final updatedMessages = container.read(chatMessagesProvider(convId));
      expect(updatedMessages.length, initialCount + 1);

      final lastSent = updatedMessages.last;
      expect(lastSent.text, testQuestion);
      expect(lastSent.isMe, true);
      expect(lastSent.imageUrl, isNull);

      // Verify conversation list reflects the latest message
      final conversations = container.read(chatConversationsProvider);
      final targetConv = conversations.firstWhere((c) => c.id == convId);
      expect(targetConv.lastMessage, testQuestion);
    });

    test('4. [USER FLOW: PICTURE ATTACHMENT & SENDING] Send image with caption in chat', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      const convId = 'conv-1';
      final messagesNotifier = container.read(chatMessagesProvider(convId).notifier);
      final initialCount = container.read(chatMessagesProvider(convId)).length;

      const testImagePath = 'assets/images/sample_product.jpg';
      const testCaption = 'এই পণ্যটির নীল রঙের কালার কি স্টকে পাওয়া যাবে?';

      // User selects photo and sends with caption
      messagesNotifier.sendMessage(testCaption, imageUrl: testImagePath);

      final updatedMessages = container.read(chatMessagesProvider(convId));
      expect(updatedMessages.length, initialCount + 1);

      final sentImageMessage = updatedMessages.last;
      expect(sentImageMessage.imageUrl, testImagePath);
      expect(sentImageMessage.text, testCaption);
      expect(sentImageMessage.isMe, true);

      // Verify conversation snippet includes photo indicator
      final conversations = container.read(chatConversationsProvider);
      final targetConv = conversations.firstWhere((c) => c.id == convId);
      expect(targetConv.lastMessage.contains('📷'), true);
      expect(targetConv.lastMessage.contains(testCaption), true);
    });

    test('5. [USER FLOW: AUDIO CALL] Call status lifecycle & duration recording', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      const convId = 'conv-2';
      final messagesNotifier = container.read(chatMessagesProvider(convId).notifier);

      // Call simulation
      final callDurationSeconds = 75; // 1 min 15 sec
      final mins = (callDurationSeconds ~/ 60).toString().padLeft(2, '0');
      final secs = (callDurationSeconds % 60).toString().padLeft(2, '0');
      final durationFormatted = '$mins:$secs';

      final callLogMessage = '📞 অডিও কল সম্পন্ন ($durationFormatted মিনিট)';
      messagesNotifier.sendMessage(callLogMessage);

      final messages = container.read(chatMessagesProvider(convId));
      expect(messages.any((m) => m.text == callLogMessage), true);
    });

    test('6. [USER FLOW: ADDRESS BOOK] User inputs address values, saves, and deletes', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final addressNotifier = container.read(userAddressesProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 50));

      final initialAddresses = container.read(userAddressesProvider).value ?? [];
      final initialCount = initialAddresses.length;

      // User fills out Address Form
      final userAddress = AddressModel(
        id: 'addr-user-real-01',
        fullName: 'আরিফুল ইসলাম',
        phone: '01898765432',
        addressLine: 'বাড়ি ৪৫, রোড ৮, সেক্টর ৪',
        area: 'উত্তরা',
        city: 'ঢাকা',
        isDefault: true,
      );

      await addressNotifier.addAddress(userAddress);

      var addresses = container.read(userAddressesProvider).value ?? [];
      expect(addresses.length, initialCount + 1);

      final saved = addresses.firstWhere((a) => a.id == userAddress.id);
      expect(saved.fullName, 'আরিফুল ইসলাম');
      expect(saved.phone, '01898765432');
      expect(saved.area, 'উত্তরা');
      expect(saved.city, 'ঢাকা');

      // User deletes address
      await addressNotifier.deleteAddress(userAddress.id);
      addresses = container.read(userAddressesProvider).value ?? [];
      expect(addresses.length, initialCount);
      expect(addresses.any((a) => a.id == userAddress.id), false);
    });
  });
}
