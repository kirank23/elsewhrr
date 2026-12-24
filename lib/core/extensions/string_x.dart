extension SentenceX on String {
  /// Ends with a full stop unless it already has its own punctuation. For text
  /// hosts write, and for lists read as a sentence.
  String get sentence {
    final t = trim();
    return t.isEmpty || RegExp(r'[.!?…:][”"’)]*$').hasMatch(t) ? t : '$t.';
  }
}
