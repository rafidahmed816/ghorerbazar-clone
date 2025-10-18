class Validators {
  static String? email(String? val) {
    if (val == null || val.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(val)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? val) {
    if (val == null || val.isEmpty) return 'Password is required';
    if (val.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? required(String? val, String fieldName) {
    if (val == null || val.isEmpty) return '$fieldName is required';
    return null;
  }

  static String? phone(String? val) {
    if (val == null || val.isEmpty) return 'Phone is required';
    if (val.length < 6) return 'Enter a valid phone number';
    return null;
  }

  static String? age(String? val) {
    if (val == null || val.isEmpty) return 'Age is required';
    final parsed = int.tryParse(val);
    if (parsed == null || parsed <= 0) return 'Enter a valid age';
    return null;
  }
}
