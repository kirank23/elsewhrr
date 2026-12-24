import 'package:elsewhrr/core/phone_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextEditingValue at(String text, [int? cursor]) => TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: cursor ?? text.length),
  );
  TextEditingValue edit(TextEditingValue from, TextEditingValue to) => const PhoneInputFormatter().formatEditUpdate(from, to);

  test('an 11th digit is ignored, at the end or in the middle', () {
    final full = at('9820012345');
    expect(edit(full, at('98200123456')), full);
    final middle = at('9820012345', 3);
    expect(edit(middle, at('98270012345', 4)), middle);
    final starts91 = at('9198200123');
    expect(edit(starts91, at('91982001234')), starts91);
  });

  test('pasted prefixes and separators are dropped', () {
    for (final pasted in <String>['+91 98200 12345', '919820012345', '09820012345', '98200-12345', '+919820012345']) {
      expect(edit(TextEditingValue.empty, at(pasted)), at('9820012345'), reason: pasted);
    }
  });

  test('a long paste is cut to 10 digits', () {
    expect(edit(TextEditingValue.empty, at('98200123456789')).text, '9820012345');
  });

  test('the cursor stays put when editing in the middle', () {
    expect(edit(at('982001234', 3), at('9827001234', 4)), at('9827001234', 4));
  });
}
