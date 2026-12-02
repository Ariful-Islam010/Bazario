import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';

// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

// Auth state stream provider
final authStateProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.map((event) => event.session?.user);
});

// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

// Live profile details provider from 'profiles' table
final userProfileDetailsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    return response;
  } catch (e) {
    return null;
  }
});

// Auth controller
final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>(
      (ref) => AuthController(ref),
    );

class AuthController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AuthController(this._ref) : super(const AsyncValue.data(null));

  SupabaseClient get _client => _ref.read(supabaseClientProvider);

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      state = const AsyncValue.data(null);
    } on AuthException catch (e) {
      state = AsyncValue.error(_mapAuthError(e.message), StackTrace.current);
    } catch (e) {
      state = AsyncValue.error(
        'একটি অপ্রত্যাশিত সমস্যা হয়েছে। পুনরায় চেষ্টা করুন।',
        StackTrace.current,
      );
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          'role': AppConstants.roleCustomer,
        },
      );
      state = const AsyncValue.data(null);
    } on AuthException catch (e) {
      state = AsyncValue.error(_mapAuthError(e.message), StackTrace.current);
    } catch (e) {
      state = AsyncValue.error(
        'নিবন্ধন করতে ব্যর্থ হয়েছে। পুনরায় চেষ্টা করুন।',
        StackTrace.current,
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    state = const AsyncValue.loading();
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
      state = const AsyncValue.data(null);
    } on AuthException catch (e) {
      state = AsyncValue.error(_mapAuthError(e.message), StackTrace.current);
    } catch (e) {
      state = AsyncValue.error(
        'রিসেট ইমেইল পাঠাতে ব্যর্থ হয়েছে।',
        StackTrace.current,
      );
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _client.auth.signOut();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('cached_orders_list');
      } catch (_) {}
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(
        'সাইন আউট করতে ব্যর্থ হয়েছে।',
        StackTrace.current,
      );
    }
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid credentials')) {
      return 'ইমেইল বা পাসওয়ার্ড সঠিক নয়।';
    } else if (lower.contains('email already registered') ||
        lower.contains('already registered')) {
      return 'এই ইমেইল দিয়ে ইতিমধ্যে একটি অ্যাকাউন্ট আছে।';
    } else if (lower.contains('password should be')) {
      return 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';
    } else if (lower.contains('user not found')) {
      return 'এই ইমেইলে কোনো অ্যাকাউন্ট পাওয়া যায়নি।';
    } else if (lower.contains('too many requests')) {
      return 'অনেকবার চেষ্টা করা হয়েছে। কিছুক্ষণ পরে আবার চেষ্টা করুন।';
    }
    return 'একটি সমস্যা হয়েছে। পুনরায় চেষ্টা করুন।';
  }
}
