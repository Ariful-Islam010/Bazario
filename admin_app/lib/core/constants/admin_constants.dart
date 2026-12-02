class AdminConstants {
  AdminConstants._();

  static const String appName = 'Bazario Admin';
  static const String appVersion = '1.0.0';

  // Replace with your actual credentials
  static const String supabaseUrl = 'https://fppqjheatnhphnxwxczy.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_0TY6r-fl_Pst9WJWpKlklA_L2e1Js1v';

  static const String currencySymbol = '৳';
  static const String roleAdmin = 'admin';

  // Order statuses
  static const List<String> orderStatuses = [
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

  static String statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'অপেক্ষমান';
      case 'processing':
        return 'প্রক্রিয়াধীন';
      case 'shipped':
        return 'পাঠানো হয়েছে';
      case 'delivered':
        return 'ডেলিভারি হয়েছে';
      case 'cancelled':
        return 'বাতিল';
      default:
        return status;
    }
  }
}
