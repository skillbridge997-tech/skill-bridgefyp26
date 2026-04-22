mixin ValidationMixin {
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required.';
    }
    final emailRegex = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validate either an email OR an 11-digit phone number (format: 03xxxxxxxxx)
  String? validateEmailOrPhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email or phone is required.';
    }

    final emailRegex = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    // Correct phone regex: starts with 03 and followed by 9 digits (total 11 digits)
    final phoneRegex = RegExp(r'^03[0-9]{9}$');

    if (emailRegex.hasMatch(value)) return null;
    if (phoneRegex.hasMatch(value)) return null;

    return 'Please enter a valid email or phone (03xxxxxxxxx).';
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required.';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    return null;
  }

  String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required.';
    }
    if (value.length < 5) {
      return 'Full name must be at least 5 characters long.';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required.';
    }
    if (value.length != 11) {
      return 'Phone number must be exactly 11 digits.';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return 'Please enter a valid phone number.';
    }
    return null;
  }

  String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Address is required.';
    }
    if (value.length < 10) {
      return 'Please enter a more detailed address.';
    }
    return null;
  }

  String? validateSimpleText(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }
}