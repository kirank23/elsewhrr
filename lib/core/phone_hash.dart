import 'dart:convert';

import 'package:crypto/crypto.dart';

/// SHA-256 of an E.164 phone number. Devices only ever send these hashes
/// for contact matching, never raw numbers.
String hashPhone(String phoneE164) => sha256.convert(utf8.encode(phoneE164)).toString();
