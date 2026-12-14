import 'package:json_annotation/json_annotation.dart';

/// Postgres `date` columns: serialised as `yyyy-MM-dd`, parsed to a UTC
/// midnight [DateTime] (date only).
class DateOnlyConverter implements JsonConverter<DateTime, String> {
  const DateOnlyConverter();

  @override
  DateTime fromJson(String json) {
    final d = DateTime.parse(json);
    return DateTime.utc(d.year, d.month, d.day);
  }

  @override
  String toJson(DateTime object) {
    final y = object.year.toString().padLeft(4, '0');
    final m = object.month.toString().padLeft(2, '0');
    final d = object.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

/// Nullable variant of [DateOnlyConverter].
class NullableDateOnlyConverter implements JsonConverter<DateTime?, String?> {
  const NullableDateOnlyConverter();

  @override
  DateTime? fromJson(String? json) =>
      json == null ? null : const DateOnlyConverter().fromJson(json);

  @override
  String? toJson(DateTime? object) =>
      object == null ? null : const DateOnlyConverter().toJson(object);
}
