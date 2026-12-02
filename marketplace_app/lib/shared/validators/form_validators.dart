class FormValidators {
  FormValidators._();

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ইমেইল ঠিকানা দিন';
    }
    final emailRegex = RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'সঠিক ইমেইল ঠিকানা দিন';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'পাসওয়ার্ড দিন';
    }
    if (value.length < 6) {
      return 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'পাসওয়ার্ড নিশ্চিত করুন';
    }
    if (value != password) {
      return 'পাসওয়ার্ড মিলছে না';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'নাম দিন';
    }
    if (value.trim().length < 3) {
      return 'নাম কমপক্ষে ৩ অক্ষরের হতে হবে';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'মোবাইল নম্বর দিন';
    }
    final phone = value.trim().replaceAll(' ', '').replaceAll('-', '');
    final phoneRegex = RegExp(r'^(?:\+880|880|0)?1[3-9]\d{8}$');
    if (!phoneRegex.hasMatch(phone)) {
      return 'সঠিক বাংলাদেশি মোবাইল নম্বর দিন';
    }
    return null;
  }

  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'এই তথ্য'} দিন';
    }
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'মূল্য দিন';
    }
    final price = double.tryParse(value.trim());
    if (price == null || price <= 0) {
      return 'সঠিক মূল্য দিন';
    }
    return null;
  }

  static String? validateStock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'স্টক পরিমাণ দিন';
    }
    final stock = int.tryParse(value.trim());
    if (stock == null || stock < 0) {
      return 'সঠিক স্টক পরিমাণ দিন';
    }
    return null;
  }

  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ঠিকানা দিন';
    }
    if (value.trim().length < 10) {
      return 'সম্পূর্ণ ঠিকানা দিন';
    }
    return null;
  }

  static String? validateProductTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'পণ্যের নাম দিন';
    }
    if (value.trim().length < 5) {
      return 'পণ্যের নাম কমপক্ষে ৫ অক্ষরের হতে হবে';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'বিবরণ দিন';
    }
    if (value.trim().length < 20) {
      return 'বিবরণ কমপক্ষে ২০ অক্ষরের হতে হবে';
    }
    if (value.trim().length > 3000) {
      return 'বিবরণ সর্বোচ্চ ৩০০০ অক্ষরের হতে পারবে';
    }
    return null;
  }

  /// Sanitizes text by stripping out script tags, suspicious html, and trimming
  static String sanitizeText(String? input) {
    if (input == null) return '';
    return input
        .replaceAll(RegExp(r'<[^>]*>|javascript:|data:', caseSensitive: false), '')
        .trim();
  }

  /// Checks if input contains potential script injection or malicious tags
  static bool hasPotentialMaliciousPayload(String? input) {
    if (input == null) return false;
    final dangerousPattern = RegExp(
      r'(<script|javascript:|data:text\/html|onload=|onerror=|<iframe|<embed)',
      caseSensitive: false,
    );
    return dangerousPattern.hasMatch(input);
  }

  /// Validates text with length and anti-injection security checks
  static String? validateSafeText(
    String? value, {
    String? fieldName,
    int minLength = 1,
    int maxLength = 255,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'এই তথ্য'} দিন';
    }
    final trimmed = value.trim();
    if (trimmed.length < minLength) {
      return '${fieldName ?? 'এই তথ্য'} কমপক্ষে $minLength অক্ষরের হতে হবে';
    }
    if (trimmed.length > maxLength) {
      return '${fieldName ?? 'এই তথ্য'} সর্বোচ্চ $maxLength অক্ষরের মধ্যে রাখুন';
    }
    if (hasPotentialMaliciousPayload(trimmed)) {
      return 'অননুমোদিত ক্যারেক্টার পাওয়া গেছে';
    }
    return null;
  }
}
