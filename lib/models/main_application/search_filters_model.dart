import 'package:tastetogether/l10n/l10n_helpers.dart';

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

  static List<String> get sortOptions => [l10n.sortBestMatch, l10n.sortTopRated];

  SearchFilters copyWith({int? sort, double? minRating}) {
    return SearchFilters(
      sort: sort ?? this.sort,
      minRating: minRating ?? this.minRating,
    );
  }
}
