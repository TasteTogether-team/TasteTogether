/// Filters sheet ke select kiye hue options (sirf UI state, API model nahi)
class SearchFilters {
  const SearchFilters({
    this.sort = 0,
    this.minRating = 0.0,
  });

  /// 0 = Best match, 1 = Top rated
  final int sort;

  /// 0 = Any
  final double minRating;

  static const List<String> sortOptions = [
    'Best match',
    'Top rated',
  ];

  SearchFilters copyWith({int? sort, double? minRating}) {
    return SearchFilters(
      sort: sort ?? this.sort,
      minRating: minRating ?? this.minRating,
    );
  }
}
