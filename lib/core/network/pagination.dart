class Paged<T> {
  const Paged({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<T> items;
  final int total;
  final int limit;
  final int offset;

  bool get hasMore => offset + limit < total;

  Paged<T> copyWithAppending(List<T> more) {
    return Paged<T>(
      items: <T>[...items, ...more],
      total: total,
      limit: limit,
      offset: offset + more.length,
    );
  }
}
