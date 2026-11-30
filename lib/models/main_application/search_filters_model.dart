
class SearchFilters {
  const SearchFilters({
    this.sort = 0,
    this.minRating = 0.0,
  });

  final int sort;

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
