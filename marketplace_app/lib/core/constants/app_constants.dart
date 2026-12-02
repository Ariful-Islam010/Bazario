import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Bazario';
  static const String appTagline = 'আপনার প্রিমিয়াম অনলাইন মার্কেটপ্লেস';
  static const String appVersion = '1.0.0';

  // Supabase - Loaded securely from environment variables (.env)
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://fppqjheatnhphnxwxczy.supabase.co';
  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? 'sb_publishable_0TY6r-fl_Pst9WJWpKlklA_L2e1Js1v';

  // Pagination
  static const int defaultPageSize = 20;
  static const int searchDebounceMs = 500;

  // Image placeholder
  static const String productPlaceholder =
      'https://via.placeholder.com/300x300/F0F0F0/BDBDBD?text=Bazario';

  // Currency
  static const String currencySymbol = '৳';
  static const String currencyCode = 'BDT';

  // Order statuses
  static const String statusPending = 'pending';
  static const String statusProcessing = 'processing';
  static const String statusShipped = 'shipped';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';

  // User roles
  static const String roleCustomer = 'customer';
  static const String roleSeller = 'seller';
  static const String roleAdmin = 'admin';

  // Shared pref keys
  static const String prefThemeMode = 'theme_mode';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefUserRole = 'user_role';
}
