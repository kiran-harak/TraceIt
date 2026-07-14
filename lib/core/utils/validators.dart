// ─────────────────────────────────────────────────────────────────────────────
//  Validators
//  Pure static validation functions. No dependencies.
//  Used by TextFormField validator callbacks throughout the app.
// ─────────────────────────────────────────────────────────────────────────────

class Validators {
  Validators._();

  // ── Email ──────────────────────────────────────────────────────────────────

  /// Accepts only @spit.ac.in addresses.
  static String? spitEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final trimmed = value.trim().toLowerCase();
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    if (!trimmed.endsWith('@spit.ac.in')) {
      return 'Only @spit.ac.in email addresses are allowed';
    }
    return null;
  }

  /// Generic email — for admin or non-SPIT cases later.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  // ── Password ───────────────────────────────────────────────────────────────

  /// Minimum 8 chars, at least one uppercase, one number.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Include at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Include at least one number';
    }
    return null;
  }

  /// Confirm password — matches against an existing value.
  static String? Function(String?) confirmPassword(String original) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return 'Please confirm your password';
      }
      if (value != original) {
        return 'Passwords do not match';
      }
      return null;
    };
  }

  // ── Name ───────────────────────────────────────────────────────────────────

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (value.trim().length > 60) {
      return 'Name must be under 60 characters';
    }
    return null;
  }

  // ── Generic required ───────────────────────────────────────────────────────

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // ── Min / Max length ───────────────────────────────────────────────────────

  static String? Function(String?) minLength(int min, {String? message}) {
    return (String? value) {
      if (value == null || value.trim().length < min) {
        return message ?? 'Must be at least $min characters';
      }
      return null;
    };
  }
}