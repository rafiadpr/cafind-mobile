class SearchHistoryEntry {
  final String query;
  final List<String> aspects;
  final DateTime searchedAt;

  SearchHistoryEntry({
    required this.query,
    required this.searchedAt,
    List<String> aspects = const [],
  }) : aspects = List.unmodifiable(aspects);

  bool get isFilter => aspects.isNotEmpty;

  String get key {
    if (!isFilter) return 'search:${query.trim().toLowerCase()}';
    final sorted = aspects.map((aspect) => aspect.toLowerCase()).toList()
      ..sort();
    return 'filter:${sorted.join('|')}';
  }

  Map<String, dynamic> toJson() => {
    'query': query,
    'aspects': aspects,
    'searchedAt': searchedAt.toUtc().toIso8601String(),
  };

  factory SearchHistoryEntry.fromJson(Map<String, dynamic> json) {
    return SearchHistoryEntry(
      query: json['query'] as String,
      aspects: (json['aspects'] as List<dynamic>).cast<String>(),
      searchedAt: DateTime.parse(json['searchedAt'] as String),
    );
  }
}
