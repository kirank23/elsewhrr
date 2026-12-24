/// Describes one mock table: how to (de)serialise rows and compute the key.
class TableSpec<M> {
  const TableSpec(this.name, this.fromJson, this.toJson, this.keyOf);

  final String name;
  final M Function(Map<String, dynamic> json) fromJson;
  final Map<String, dynamic> Function(M row) toJson;
  final String Function(M row) keyOf;

  /// Untyped helpers used by the persistence layer.
  Map<String, dynamic> encode(Object? row) => toJson(row as M);
  String key(Object? row) => keyOf(row as M);
}
