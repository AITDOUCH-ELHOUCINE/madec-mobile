class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.pages,
  });

  final List<T> items;
  final int total;
  final int page;
  final int pageSize;
  final int pages;

  bool get hasMore => page < pages;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromMap,
  ) {
    final rawItems = json['items'] as List? ?? [];
    return PaginatedResponse(
      items: rawItems.map((e) => fromMap(e as Map<String, dynamic>)).toList(),
      total: (json['total'] as num?)?.toInt() ?? rawItems.length,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? rawItems.length,
      pages: (json['pages'] as num?)?.toInt() ?? 1,
    );
  }
}
