
class ExploreFeedResponse {
  final List<String> categories;
  final List<ExploreRestaurantModel> popularRestaurants;
  final List<ExploreDishModel> trendingDishes;
  final List<ExploreRestaurantModel> nearby;

  ExploreFeedResponse({
    required this.categories,
    required this.popularRestaurants,
    required this.trendingDishes,
    required this.nearby,
  });

  factory ExploreFeedResponse.fromJson(Map<String, dynamic> json) {
    return ExploreFeedResponse(
      categories: (json['categories'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      popularRestaurants: (json['popularRestaurants'] as List? ?? [])
          .map((e) => ExploreRestaurantModel.fromJson(
              e as Map<String, dynamic>))
          .toList(),
      trendingDishes: (json['trendingDishes'] as List? ?? [])
          .map((e) => ExploreDishModel.fromJson(
              e as Map<String, dynamic>))
          .toList(),
      nearby: (json['nearby'] as List? ?? [])
          .map((e) => ExploreRestaurantModel.fromJson(
              e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ExploreRestaurantModel {
  final String id;
  final String name;
  final String cuisine;
  final String neighborhood;
  final String address;
  final double lat;
  final double lng;
  final String? photoUrl;
  final String description;
  final double avgRating;
  final int reviewCount;
  final bool isSaved;
  final DateTime? createdAt;

  ExploreRestaurantModel({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.neighborhood,
    required this.address,
    required this.lat,
    required this.lng,
    this.photoUrl,
    required this.description,
    required this.avgRating,
    required this.reviewCount,
    required this.isSaved,
    this.createdAt,
  });

  factory ExploreRestaurantModel.fromJson(Map<String, dynamic> json) {
    return ExploreRestaurantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      cuisine: json['cuisine'] ?? '',
      neighborhood: json['neighborhood'] ?? '',
      address: json['address'] ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      photoUrl: json['photoUrl'],
      description: json['description'] ?? '',
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] ?? 0,
      isSaved: json['isSaved'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}

class ExploreDishModel {
  final String id;
  final String restaurantId;
  final String name;
  final String? photoUrl;
  final int priceCents;
  final double avgRating;
  final int reviewCount;
  final bool isSaved;
  final String restaurantName;
  final DateTime? createdAt;

  ExploreDishModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.photoUrl,
    required this.priceCents,
    required this.avgRating,
    required this.reviewCount,
    required this.isSaved,
    required this.restaurantName,
    this.createdAt,
  });

  factory ExploreDishModel.fromJson(Map<String, dynamic> json) {
    return ExploreDishModel(
      id: json['id'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photoUrl'],
      priceCents: json['priceCents'] ?? 0,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] ?? 0,
      isSaved: json['isSaved'] ?? false,
      restaurantName: json['restaurantName'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}
