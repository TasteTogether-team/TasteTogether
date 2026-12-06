import 'package:tastetogether/models/main_application/dishesapimodels/trending_dishes_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_list_model.dart';
import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';


/// Search screen ki ek row. API ke Search / Restaurant models ko aik shakal
/// mein laata hai taake list aur filters aik hi tarah kaam karein.
class SearchResult {
  const SearchResult({
    required this.id,
    required this.isDish,
    required this.name,
    required this.subtitle,
    required this.rating,
    required this.reviewCount,
    this.photoUrl,
  });

  /// Dish ya restaurant ki id (isDish se pata chalta hai kaunsi)
  final String id;
  final bool isDish;
  final String name;
  final String subtitle;
  final double rating;
  final int reviewCount;
  final String? photoUrl;

  String get countLabel => '(${lnum(reviewCount)})';

  static String _restaurantSubtitle(String cuisine, String neighborhood) =>
      neighborhood.isEmpty ? cuisine : '$cuisine · $neighborhood';

  factory SearchResult.fromSearchRestaurant(SearchRestaurantModel r) =>
      SearchResult(
        id: r.id,
        isDish: false,
        name: r.name,
        subtitle: _restaurantSubtitle(r.cuisine, r.neighborhood),
        rating: r.avgRating,
        reviewCount: r.reviewCount,
        photoUrl: r.photoUrl,
      );

  factory SearchResult.fromSearchDish(SearchDishModel d) => SearchResult(
    id: d.id,
    isDish: true,
    name: d.name,
    subtitle: d.restaurantName,
    rating: d.avgRating,
    reviewCount: d.reviewCount,
    photoUrl: d.photoUrl,
  );

  factory SearchResult.fromTrendingDish(TrendingDishModel d) => SearchResult(
    id: d.id,
    isDish: true,
    name: d.name,
    subtitle: d.restaurantName,
    rating: d.avgRating,
    reviewCount: d.reviewCount,
    photoUrl: d.photoUrl,
  );

  factory SearchResult.fromListItem(RestaurantListItem r) => SearchResult(
    id: r.id,
    isDish: false,
    name: r.name,
    subtitle: _restaurantSubtitle(r.cuisine, r.neighborhood),
    rating: r.avgRating,
    reviewCount: r.reviewCount,
    photoUrl: r.photoUrl,
  );
}