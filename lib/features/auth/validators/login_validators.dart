class LoginValidators {
  LoginValidators._();

  /// Full name: required, minimum 6 characters, letters and spaces only.
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }

    final trimmed = value.trim();

    if (trimmed.length < 6) {
      return 'Full name must be at least 6 characters';
    }

    if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(trimmed)) {
      return 'Full name must contain letters only';
    }

    return null;
  }

  /// Phone: required, exactly 10 digits, must start with 97 or 98.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final digits = value.trim();

    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Phone number must contain digits only';
    }

    if (digits.length != 10) {
      return 'Phone number must be exactly 10 digits';
    }

    if (!RegExp(r'^(97|98)\d{8}$').hasMatch(digits)) {
      return 'Phone number must start with 97 or 98';
    }

    return null;
  }

  /// Password: required, minimum 8 characters.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    return null;
  }
}
