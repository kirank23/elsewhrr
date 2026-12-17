extension IterableX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T e) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }

  int sumBy(int Function(T e) f) => fold(0, (a, e) => a + f(e));

  Map<K, List<T>> groupBy<K>(K Function(T e) key) {
    final out = <K, List<T>>{};
    for (final e in this) {
      out.putIfAbsent(key(e), () => <T>[]).add(e);
    }
    return out;
  }
}

extension StringX on String {
  String get capitalised => isEmpty ? this : this[0].toUpperCase() + substring(1);

  /// "Rohan Mehta" → "RM"
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String get firstName => trim().split(RegExp(r'\s+')).first;
}

/// "Aditi", "Aditi and Sahil", "Aditi, Sahil and Neha".
String joinNames(Iterable<String> names) {
  final l = names.toList();
  return l.length < 2 ? l.join() : '${l.sublist(0, l.length - 1).join(', ')} and ${l.last}';
}
