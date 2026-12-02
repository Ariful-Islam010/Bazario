import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final adminSupabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final adminAuthStateProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(adminSupabaseClientProvider);
  return client.auth.onAuthStateChange.map((e) => e.session?.user);
});

final adminCurrentUserProvider = Provider<User?>((ref) {
  ref.watch(adminAuthStateProvider);
  return ref.watch(adminSupabaseClientProvider).auth.currentUser;
});

final isAdminProvider = FutureProvider<bool>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) return false;

  // 1. Check user metadata first
  if (user.userMetadata?['role'] == 'admin') return true;

  // 2. Check profiles table in Supabase
  try {
    final res = await client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    return res != null && res['role'] == 'admin';
  } catch (e) {
    return false;
  }
});

final adminAuthControllerProvider =
    StateNotifierProvider<AdminAuthController, AsyncValue<void>>(
      (ref) => AdminAuthController(ref),
    );

class AdminAuthController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  AdminAuthController(this._ref) : super(const AsyncValue.data(null));

  SupabaseClient get _client => _ref.read(adminSupabaseClientProvider);

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final authRes = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = authRes.user ?? _client.auth.currentUser;
      if (user == null) {
        state = AsyncValue.error('ইউজার সেশন তৈরি হয়নি।', StackTrace.current);
        return false;
      }

      // Check role directly from profiles table
      final res = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      final role = (res?['role'] as String?) ?? (user.userMetadata?['role'] as String?);
      if (role != 'admin') {
        await _client.auth.signOut();
        state = AsyncValue.error(
          'আপনার অ্যাডমিন অ্যাক্সেস নেই (রোল: $role)।',
          StackTrace.current,
        );
        return false;
      }

      state = const AsyncValue.data(null);
      return true;
    } on AuthException catch (e) {
      final lowerMsg = e.message.toLowerCase();
      final msg = lowerMsg.contains('invalid')
          ? 'ইমেইল বা পাসওয়ার্ড সঠিক নয়।'
          : lowerMsg.contains('confirm')
              ? 'ইমেইলটি ভেরিফাই করা হয়নি (Email not confirmed)।'
              : 'লগইন ব্যর্থ: ${e.message}';
      state = AsyncValue.error(msg, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error('একটি সমস্যা হয়েছে: $e', StackTrace.current);
      return false;
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    state = const AsyncValue.data(null);
  }
}
