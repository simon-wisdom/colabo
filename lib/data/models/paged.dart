/// One page of a paginated list. Uses a cursor so the server can choose the paging method.
class Paged<T> {
  const Paged({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  factory Paged.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) fromItem,
  ) {
    return Paged<T>(
      items: (json['items'] as List<dynamic>)
          .map((e) => fromItem(e as Map<String, dynamic>))
          .toList(),
      hasMore: json['has_more'] as bool,
      nextCursor: json['next_cursor'] as String?,
    );
  }

  final List<T> items;
  final bool hasMore;
  final String? nextCursor;

  Map<String, dynamic> toJson(
    Map<String, dynamic> Function(T item) toItem,
  ) {
    return <String, dynamic>{
      'items': items.map(toItem).toList(),
      'has_more': hasMore,
      'next_cursor': nextCursor,
    };
  }
}
