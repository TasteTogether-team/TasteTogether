import 'package:tastetogether/models/main_application/dishesapimodels/trending_dishes_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_list_model.dart';
import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';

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

  final String id;
  final bool isDish;
  final String name;
  final String subtitle;
  final double rating;
  final int reviewCount;
  final String? photoUrl;

  String get countLabel => '($reviewCount)';

  static String restaurantSubtitle(String cuisine, String neighborhood) =>
      neighborhood.isEmpty ? cuisine : '$cuisine · $neighborhood';

  factory SearchResult.fromSearchRestaurant(SearchRestaurantModel r) =>
      SearchResult(
        id: r.id,
        isDish: false,
        name: r.name,
        subtitle: restaurantSubtitle(r.cuisine, r.neighborhood),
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
    subtitle: restaurantSubtitle(r.cuisine, r.neighborhood),
    rating: r.avgRating,
    reviewCount: r.reviewCount,
    photoUrl: r.photoUrl,
  );
}
