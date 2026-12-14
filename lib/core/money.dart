/// Money is always integer paise. Never use `double` for money.
typedef Paise = int;

/// Money helpers: formatting with Indian digit grouping and rupee rounding.
abstract final class Money {
  /// 100 paise = ₹1.
  static const int paisePerRupee = 100;

  /// Builds paise from whole rupees.
  static Paise rupees(int rupees) => rupees * paisePerRupee;

  /// `₹2,877`, `₹1,00,000`, `₹12.50`, `-₹72`. No decimals unless non-zero paise.
  static String format(Paise paise, {bool showPlus = false}) {
    final negative = paise < 0;
    final abs = paise.abs();
    final rupeesPart = abs ~/ paisePerRupee;
    final paisePart = abs % paisePerRupee;
    final grouped = groupIndian(rupeesPart);
    final decimals = paisePart == 0 ? '' : '.${paisePart.toString().padLeft(2, '0')}';
    final sign = negative ? '-' : (showPlus && paise > 0 ? '+' : '');
    return '$sign₹$grouped$decimals';
  }

  /// Compact form for dashboards: ₹8.4L, ₹1.2Cr, ₹12.5K, else [format].
  static String compact(Paise paise) {
    final rupees = paise / paisePerRupee;
    final sign = rupees < 0 ? '-' : '';
    final a = rupees.abs();
    String trim(double v) {
      final s = v.toStringAsFixed(1);
      return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
    }

    if (a >= 10000000) return '$sign₹${trim(a / 10000000)}Cr';
    if (a >= 100000) return '$sign₹${trim(a / 100000)}L';
    if (a >= 10000) return '$sign₹${trim(a / 1000)}K';
    return format(paise);
  }

  /// Indian digit grouping: 1234567 → 12,34,567.
  static String groupIndian(int value) {
    final s = value.abs().toString();
    if (s.length <= 3) return value < 0 ? '-$s' : s;
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    final out = '${parts.join(',')},$last3';
    return value < 0 ? '-$out' : out;
  }

  /// Largest multiple of 100 paise ≤ [paise].
  static Paise floorToRupee(Paise paise) {
    final r = paise % paisePerRupee; // Dart % is non-negative for positive divisor.
    return paise - r;
  }

  /// Rounds half-up to a whole rupee (multiple of 100 paise).
  static Paise roundToRupee(Paise paise) {
    final floor = floorToRupee(paise);
    return paise - floor >= 50 ? floor + paisePerRupee : floor;
  }

  /// Integer `numerator / denominator` rounded half-up, for basis-point maths.
  static int divRoundHalfUp(int numerator, int denominator) {
    assert(denominator > 0, 'denominator must be positive');
    final q = numerator ~/ denominator;
    final r = numerator - q * denominator;
    if (numerator >= 0) return r * 2 >= denominator ? q + 1 : q;
    return -r * 2 > denominator ? q - 1 : q;
  }

  /// `1800` → `18%`, `1550` → `15.5%`.
  static String formatBps(int bps) {
    final whole = bps ~/ 100;
    final frac = bps % 100;
    if (frac == 0) return '$whole%';
    final f = frac % 10 == 0 ? (frac ~/ 10).toString() : frac.toString().padLeft(2, '0');
    return '$whole.$f%';
  }

  static const Map<String, String> _symbols = <String, String>{'USD': r'US$', 'EUR': '€', 'GBP': '£', 'AED': 'AED ', 'SGD': r'S$', 'AUD': r'A$'};

  /// Display-only estimate of [paise] in a foreign currency, e.g. `≈ US$34.52`.
  /// Never used for charging: everything is billed in INR.
  static String estimate(int paise, String currency, double inrPerUnit) {
    final v = paise / 100 / inrPerUnit;
    return '≈ ${_symbols[currency] ?? '$currency '}${v.toStringAsFixed(2)}';
  }
}
