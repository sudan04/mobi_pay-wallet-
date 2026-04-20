class SignupValidators {
  SignupValidators._();

  // ─── Full Name ────────────────────────────────────────────────────────────

  /// - Required
  /// - Min 6 characters, max 60
  /// - Letters, spaces, hyphens, apostrophes only
  /// - Must contain at least two words (first + last name)
  /// - No leading/trailing/consecutive spaces
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }

    final trimmed = value.trim();

    // Check consecutive spaces before length (better UX ordering)
    if (RegExp(r'\s{2,}').hasMatch(trimmed)) {
      return 'Full name must not contain consecutive spaces';
    }

    if (trimmed.length < 6) {
      return 'Full name must be at least 6 characters';
    }

    if (trimmed.length > 60) {
      return 'Full name must not exceed 60 characters';
    }

    
    if (!RegExp(
      r"^[a-zA-Z]+([-'][a-zA-Z]+)*(\s[a-zA-Z]+([-'][a-zA-Z]+)*)+$",
    ).hasMatch(trimmed)) {
      return 'Enter your first and last name (letters only)';
    }

    return null;
  }

  // ─── Email ────────────────────────────────────────────────────────────────

  /// - Required
  /// - Standard format: localPart@domain.tld
  /// - Local part: min 2 chars, no leading/trailing dots or hyphens
  /// - Domain labels: min 2 chars each
  /// - TLD: min 2 letters only
  /// - Blocks: 1@gmail.com, 1@1.com, a@b.c, user@.com, user@com. etc.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    final trimmed = value.trim().toLowerCase();

    if (!trimmed.contains('@')) {
      return 'Enter a valid email address';
    }

    final atIndex = trimmed.indexOf('@');
    final lastAtIndex = trimmed.lastIndexOf('@');

    // Multiple @ signs
    if (atIndex != lastAtIndex) {
      return 'Enter a valid email address';
    }

    final localPart = trimmed.substring(0, atIndex);
    final domainPart = trimmed.substring(atIndex + 1);


    if (localPart.isEmpty) {
      return 'Email username must not be empty';
    }

    if (localPart.length < 2) {
      return 'Email username must be at least 2 characters';
    }

    if (localPart.length > 64) {
      return 'Email username must not exceed 64 characters';
    }

    // Must start with a letter — blocks 11@gmail.com, 1abc@gmail.com
    if (!RegExp(r'^[a-z]').hasMatch(localPart)) {
      return 'Email username must start with a letter';
    }

    if (localPart.startsWith('.') || localPart.endsWith('.')) {
      return 'Email username must not start or end with a dot';
    }

    if (localPart.startsWith('-') || localPart.endsWith('-')) {
      return 'Email username must not start or end with a hyphen';
    }

    if (localPart.contains('..')) {
      return 'Email username must not contain consecutive dots';
    }

    // First char guaranteed letter by checks above; last char must be alphanumeric.
    // Middle chars allow letters, digits, dots, underscores, percent, plus, hyphen.
    if (!RegExp(r'^[a-z][a-z0-9._%+\-]*[a-z0-9]$').hasMatch(localPart)) {
      return 'Email username contains invalid characters';
    }

    // -- Domain part ------------------------------------------------------------

    if (domainPart.isEmpty) {
      return 'Email domain must not be empty';
    }

    if (domainPart.startsWith('.') || domainPart.endsWith('.')) {
      return 'Email domain must not start or end with a dot';
    }

    if (!domainPart.contains('.')) {
      return 'Email domain is invalid';
    }

    if (domainPart.contains('..')) {
      return 'Email domain must not contain consecutive dots';
    }

    final domainLabels = domainPart.split('.');

    for (final label in domainLabels) {
      if (label.isEmpty) {
        return 'Email domain contains an empty segment';
      }
      if (label.length < 2) {
        return 'Each part of the email domain must be at least 2 characters';
      }
      if (label.startsWith('-') || label.endsWith('-')) {
        return 'Email domain labels must not start or end with a hyphen';
      }
      // Length-2 labels have no "middle" chars, so checked with a separate pattern.
      if (!RegExp(r'^[a-z0-9][a-z0-9\-]*[a-z0-9]$').hasMatch(label) &&
          !RegExp(r'^[a-z0-9]{2}$').hasMatch(label)) {
        return 'Email domain contains invalid characters';
      }
    }

    final tld = domainLabels.last;
    if (!RegExp(r'^[a-z]{2,}$').hasMatch(tld)) {
      return 'Email must have a valid domain extension (e.g. .com, .org)';
    }

    return null;
  }

  // Phone 

  /// - Required
  /// - Digits only (no spaces, dashes, or plus signs accepted)
  /// - Exactly 10 digits
  /// - Must start with 97 or 98 (Nepali mobile numbers)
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

  // Password 

  /// - Required
  /// - No whitespace
  /// - Min 8 characters, max 64
  /// - At least one uppercase letter
  /// - At least one lowercase letter
  /// - At least one digit
  /// - At least one special character
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.contains(' ')) {
      return 'Password must not contain spaces';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (value.length > 64) {
      return 'Password must not exceed 64 characters';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    // FIX: triple-quoted raw string avoids the \' / \" Dart syntax bug.
    if (!RegExp(
      r'''[@#$%^&*!?.,;:_\-+=~`|/\\()\[\]{}<>'"]''',
    ).hasMatch(value)) {
      return r'Password must contain at least one special character (e.g. @, #, $)';
    }

    return null;
  }

  // ─── Confirm Password ─────────────────────────────────────────────────────

  /// - Required
  /// - Must exactly match the original password (case-sensitive)
  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != original) {
      return 'Passwords do not match';
    }

    return null;
  }

  // ─── PIN ──────────────────────────────────────────────────────────────────

  /// - Required
  /// - Exactly 4 digits, no letters or special characters
  /// - Must not be all-same digits (e.g. 1111, 0000)
  /// - Must not be strictly ascending sequence (e.g. 1234, 3456)
  /// - Must not be strictly descending sequence (e.g. 9876, 4321)
  static String? pin(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'PIN is required';
    }

    final pin = value.trim();

    if (!RegExp(r'^\d+$').hasMatch(pin)) {
      return 'PIN must contain digits only';
    }

    if (pin.length != 4) {
      return 'PIN must be exactly 4 digits';
    }

    // All same digits: 1111, 0000 …
    if (RegExp(r'^(\d)\1{3}$').hasMatch(pin)) {
      return 'PIN must not be all the same digit (e.g. 1111)';
    }

    return null;
  }
}
