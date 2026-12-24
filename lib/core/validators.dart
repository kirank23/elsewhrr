/// Form validators. Each returns `null` when valid, else a short human message.
abstract final class Validators {
  static final RegExp _phone = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _username = RegExp(r'^[a-z0-9_.]{3,20}$');
  static final RegExp _otp = RegExp(r'^\d{6}$');
  static final RegExp _upi = RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$');

  /// Strips spaces, dashes and a leading +91 / 0.
  static String normalisePhone(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
    if (digits.length == 11 && digits.startsWith('0')) digits = digits.substring(1);
    return digits;
  }

  static String toE164(String input) => '+91${normalisePhone(input)}';

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter your mobile number';
    if (!_phone.hasMatch(normalisePhone(v))) return 'Enter a valid 10-digit mobile number';
    return null;
  }

  static String? otp(String? v) {
    if (v == null || !_otp.hasMatch(v)) return 'Enter the 6-digit code';
    return null;
  }

  static String? email(String? v, {bool required = false}) {
    if (v == null || v.trim().isEmpty) return required ? 'Enter your email' : null;
    if (!_email.hasMatch(v.trim())) return 'That email doesn’t look right';
    return null;
  }

  static String? username(String? v) {
    if (v == null || v.isEmpty) return 'Pick a username';
    if (v.length < 3) return 'At least 3 characters';
    if (v.length > 20) return 'At most 20 characters';
    if (!_username.hasMatch(v)) return 'Use lowercase letters, numbers, . or _';
    return null;
  }

  static String? name(String? v) {
    if (v == null || v.trim().length < 2) return 'Enter your name';
    if (v.trim().length > 60) return 'That’s a bit long';
    return null;
  }

  static String? required(String? v, [String message = 'This field is required']) {
    if (v == null || v.trim().isEmpty) return message;
    return null;
  }

  static String? upiId(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter your UPI ID';
    if (!_upi.hasMatch(v.trim())) return 'UPI IDs look like name@bank';
    return null;
  }

  static String? url(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final uri = Uri.tryParse(v.trim());
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https')) || uri.host.isEmpty) {
      return 'Enter a full link starting with https://';
    }
    return null;
  }

  static String? minLength(String? v, int n, String label) {
    if (v == null || v.trim().length < n) return '$label needs at least $n characters';
    return null;
  }
}
