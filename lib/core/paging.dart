/// One page of a list that can grow without limit. The repository cuts the
/// page, so a screen never holds the whole list.
class Paged<T> {
  const Paged({required this.items, required this.total, this.page = 0, this.pageSize = defaultPageSize});

  /// Cuts page [page] (from 0) out of [all]. A page past the end, left behind
  /// by a list that shrank, falls back to the last one.
  factory Paged.of(List<T> all, {int page = 0, int pageSize = defaultPageSize}) {
    final last = all.isEmpty ? 0 : (all.length - 1) ~/ pageSize;
    final p = page.clamp(0, last);
    return Paged<T>(items: all.skip(p * pageSize).take(pageSize).toList(), total: all.length, page: p, pageSize: pageSize);
  }

  static const int defaultPageSize = 20;

  final List<T> items;

  /// How many there are across every page.
  final int total;
  final int page;
  final int pageSize;

  int get pages => total == 0 ? 1 : (total - 1) ~/ pageSize + 1;
  int get first => total == 0 ? 0 : page * pageSize + 1;
  int get last => page * pageSize + items.length;

  Paged<R> map<R>(R Function(T item) f) => Paged<R>(items: items.map(f).toList(), total: total, page: page, pageSize: pageSize);
}
