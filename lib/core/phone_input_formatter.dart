import 'package:flutter/services.dart';

/// Keeps a mobile number field to 10 digits. The field shows +91 itself, so a
/// pasted or autofilled +91 / 0 prefix is dropped, not counted.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  static const int length = 10;
  static final RegExp _nonDigit = RegExp('[^0-9]');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final all = newValue.text.replaceAll(_nonDigit, '');
    var digits = all.replaceFirst(RegExp('^0+'), '');
    final hasCountryCode = digits.startsWith('91') && (digits.length == length + 2 || newValue.text.trimLeft().startsWith('+91'));
    if (hasCountryCode) digits = digits.substring(2);
    // One more key in a full field changes nothing, wherever the cursor is.
    if (digits.length == length + 1 && oldValue.text.length == length) return oldValue;
    final dropped = all.length - digits.length;
    if (digits.length > length) digits = digits.substring(0, length);

    final end = newValue.selection.end;
    final beforeCursor = end < 0 ? all.length : newValue.text.substring(0, end).replaceAll(_nonDigit, '').length;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: (beforeCursor - dropped).clamp(0, digits.length)),
    );
  }
}
