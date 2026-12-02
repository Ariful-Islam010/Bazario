import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../product/models/product_model.dart';

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, List<ProductModel>>((ref) {
  return WishlistNotifier(ref);
});

final isWishlistedProvider = Provider.family<bool, String>((ref, productId) {
  final wishlist = ref.watch(wishlistProvider);
  return wishlist.any((p) => p.id == productId);
});

class WishlistNotifier extends StateNotifier<List<ProductModel>> {
  final Ref _ref;
  static const String _kWishlistKey = 'bazario_local_wishlist';

  WishlistNotifier(this._ref) : super([]) {
    loadWishlist();
    _ref.listen<dynamic>(currentUserProvider, (previous, next) {
      if (previous != next) {
        loadWishlist();
      }
    });
  }

  Future<void> _saveToLocal(List<ProductModel> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = items.map((p) => p.toJson()).toList();
      await prefs.setString(_kWishlistKey, jsonEncode(jsonList));
    } catch (_) {}
  }

  Future<List<ProductModel>> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_kWishlistKey);
      if (data != null && data.isNotEmpty) {
        final decoded = jsonDecode(data) as List;
        return decoded
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _clearLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kWishlistKey);
    } catch (_) {}
  }

  Future<void> loadWishlist() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      final local = await _loadFromLocal();
      if (local.isNotEmpty) {
        state = local;
      }
      return;
    }

    try {
      final client = _ref.read(supabaseClientProvider);

      // Merge any local guest items into Supabase
      final local = await _loadFromLocal();
      if (local.isNotEmpty) {
        for (final p in local) {
          try {
            await client.from('wishlists').upsert({
              'user_id': user.id,
              'product_id': p.id,
            });
          } catch (_) {}
        }
        await _clearLocal();
      }

      // Fetch from Supabase
      final res = await client
          .from('wishlists')
          .select('product_id, products(*, profiles(full_name), categories(name))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final List<ProductModel> remoteList = [];
      for (final row in (res as List)) {
        final prodData = row['products'] as Map<String, dynamic>?;
        if (prodData != null) {
          remoteList.add(ProductModel.fromJson(prodData));
        }
      }
      state = remoteList;
    } catch (_) {
      final local = await _loadFromLocal();
      if (local.isNotEmpty) {
        state = local;
      }
    }
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final isPresent = state.any((p) => p.id == product.id);
    final user = _ref.read(currentUserProvider);

    if (isPresent) {
      final updated = state.where((p) => p.id != product.id).toList();
      state = updated;
      if (user == null) {
        await _saveToLocal(updated);
      } else {
        try {
          final client = _ref.read(supabaseClientProvider);
          await client
              .from('wishlists')
              .delete()
              .eq('user_id', user.id)
              .eq('product_id', product.id);
        } catch (_) {}
      }
    } else {
      final updated = [product, ...state];
      state = updated;
      if (user == null) {
        await _saveToLocal(updated);
      } else {
        try {
          final client = _ref.read(supabaseClientProvider);
          await client.from('wishlists').insert({
            'user_id': user.id,
            'product_id': product.id,
          });
        } catch (_) {}
      }
    }
  }

  bool isWishlisted(String productId) {
    return state.any((p) => p.id == productId);
  }

  Future<void> addToWishlist(ProductModel product) async {
    if (!state.any((p) => p.id == product.id)) {
      await toggleWishlist(product);
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    final existing = state.where((p) => p.id == productId).firstOrNull;
    if (existing != null) {
      await toggleWishlist(existing);
    }
  }
}
