import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../product/models/product_model.dart';
import '../models/cart_item_model.dart';

// Cart provider - fetches from Supabase and manages local state
final cartProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<List<CartItemModel>>>(
      (ref) => CartNotifier(ref),
    );

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).whenOrNull(
        data: (items) => items.fold<int>(0, (int sum, i) => sum + i.quantity),
      ) ??
      0;
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).whenOrNull(
        data: (items) => items.fold<double>(
          0.0,
          (double sum, i) =>
              sum + (i.product?.effectivePrice ?? 0.0) * i.quantity,
        ),
      ) ??
      0.0;
});

class CartNotifier extends StateNotifier<AsyncValue<List<CartItemModel>>> {
  final Ref _ref;
  static const String _kGuestCartKey = 'bazario_guest_cart';

  CartNotifier(this._ref) : super(const AsyncValue.data([])) {
    loadCart();
    // Listen for auth state transitions to automatically merge guest carts
    _ref.listen<dynamic>(currentUserProvider, (previous, next) {
      if (previous != next) {
        loadCart();
      }
    });
  }

  Future<void> _saveToLocal(List<CartItemModel> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = items.map((i) => i.toJson()).toList();
      await prefs.setString(_kGuestCartKey, jsonEncode(jsonList));
    } catch (_) {}
  }

  Future<List<CartItemModel>> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_kGuestCartKey);
      if (data != null && data.isNotEmpty) {
        final decoded = jsonDecode(data) as List;
        return decoded
            .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _clearLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kGuestCartKey);
    } catch (_) {}
  }

  Future<void> loadCart() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      final localItems = await _loadFromLocal();
      if (localItems.isNotEmpty) {
        state = AsyncValue.data(localItems);
      } else if (state.valueOrNull == null) {
        state = const AsyncValue.data([]);
      }
      return;
    }

    try {
      final client = _ref.read(supabaseClientProvider);

      // 1. Check if there are local guest items to merge into Supabase
      final localItems = await _loadFromLocal();
      if (localItems.isNotEmpty) {
        for (final item in localItems) {
          try {
            final existing = await client
                .from('cart_items')
                .select('id, quantity')
                .eq('user_id', user.id)
                .eq('product_id', item.productId)
                .maybeSingle();

            if (existing != null) {
              final oldQty = existing['quantity'] as int? ?? 1;
              await client
                  .from('cart_items')
                  .update({'quantity': oldQty + item.quantity})
                  .eq('id', existing['id']);
            } else {
              await client.from('cart_items').insert({
                'user_id': user.id,
                'product_id': item.productId,
                'quantity': item.quantity,
              });
            }
          } catch (_) {}
        }
        await _clearLocal();
      }

      // 2. Fetch unified cart from Supabase
      final response = await client
          .from('cart_items')
          .select('*, products(*, profiles(full_name), categories(name))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final items = (response as List)
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList();

      state = AsyncValue.data(items);
    } catch (e) {
      // Offline fallback: load from local or keep current
      final localItems = await _loadFromLocal();
      if (localItems.isNotEmpty) {
        state = AsyncValue.data(localItems);
      } else if (state.valueOrNull == null) {
        state = const AsyncValue.data([]);
      }
    }
  }

  Future<void> addToCart(
    String productId, {
    int quantity = 1,
    ProductModel? product,
  }) async {
    final user = _ref.read(currentUserProvider);
    final currentItems = state.valueOrNull ?? [];

    // Find ProductModel if not passed
    ProductModel? prod = product;
    if (prod == null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        final res = await client
            .from('products')
            .select('*, profiles(full_name), categories(name)')
            .eq('id', productId)
            .maybeSingle();
        if (res != null) {
          prod = ProductModel.fromJson(res);
        }
      } catch (_) {}
    }

    final existingIndex =
        currentItems.indexWhere((i) => i.productId == productId);
    final List<CartItemModel> updatedList;

    if (existingIndex >= 0) {
      final existingItem = currentItems[existingIndex];
      updatedList = List<CartItemModel>.from(currentItems);
      updatedList[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
        product: prod ?? existingItem.product,
      );
    } else {
      final newItem = CartItemModel(
        id: 'cart-${DateTime.now().millisecondsSinceEpoch}',
        userId: user?.id ?? 'guest',
        productId: productId,
        quantity: quantity,
        product: prod,
        createdAt: DateTime.now(),
      );
      updatedList = [newItem, ...currentItems];
    }

    // Update state immediately for zero-lag UI response
    state = AsyncValue.data(updatedList);
    if (user == null) {
      await _saveToLocal(updatedList);
    }

    // Sync with Supabase if logged in
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        if (existingIndex >= 0) {
          final item = currentItems[existingIndex];
          await client
              .from('cart_items')
              .update({'quantity': item.quantity + quantity})
              .eq('id', item.id);
        } else {
          await client.from('cart_items').insert({
            'user_id': user.id,
            'product_id': productId,
            'quantity': quantity,
          });
        }
      } catch (e) {
        // Kept in local state safely if offline or backend unconfigured
      }
    }
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    final currentItems = state.valueOrNull ?? [];
    final updatedList = List<CartItemModel>.from(currentItems);
    final index = updatedList.indexWhere((i) => i.id == cartItemId || i.productId == cartItemId);

    if (index >= 0) {
      if (quantity <= 0) {
        updatedList.removeAt(index);
      } else {
        updatedList[index] = updatedList[index].copyWith(quantity: quantity);
      }
      state = AsyncValue.data(updatedList);
      final user = _ref.read(currentUserProvider);
      if (user == null) {
        await _saveToLocal(updatedList);
      }
    }

    final user = _ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        if (quantity <= 0) {
          await client.from('cart_items').delete().eq('id', cartItemId);
        } else {
          await client
              .from('cart_items')
              .update({'quantity': quantity})
              .eq('id', cartItemId);
        }
      } catch (e) {
        // Fallback to local state if offline
      }
    }
  }

  Future<void> removeItem(String cartItemIdOrProductId) async {
    final currentItems = state.valueOrNull ?? [];
    final matchingItem = currentItems
        .where((i) =>
            i.id == cartItemIdOrProductId ||
            i.productId == cartItemIdOrProductId)
        .firstOrNull;

    final remaining = currentItems
        .where((i) =>
            i.id != cartItemIdOrProductId &&
            i.productId != cartItemIdOrProductId)
        .toList();
    state = AsyncValue.data(remaining);

    final user = _ref.read(currentUserProvider);
    if (user == null) {
      await _saveToLocal(remaining);
    } else {
      try {
        final client = _ref.read(supabaseClientProvider);
        if (matchingItem != null &&
            matchingItem.id.isNotEmpty &&
            !matchingItem.id.startsWith('cart-')) {
          await client.from('cart_items').delete().eq('id', matchingItem.id);
        } else {
          await client
              .from('cart_items')
              .delete()
              .eq('user_id', user.id)
              .eq('product_id', cartItemIdOrProductId);
        }
      } catch (e) {
        // Local state already updated
      }
    }
  }

  Future<void> clearCart() async {
    state = const AsyncValue.data([]);
    await _clearLocal();

    final user = _ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        await client.from('cart_items').delete().eq('user_id', user.id);
      } catch (e) {
        // Local state already cleared
      }
    }
  }

  bool isInCart(String productId) {
    return state.valueOrNull?.any((i) => i.productId == productId) ?? false;
  }
}
