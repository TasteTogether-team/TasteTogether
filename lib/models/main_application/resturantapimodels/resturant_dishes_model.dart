
// Represents the paginated response containing restaurant dishes.
class RestaurantDishesResponse {
  final List<RestaurantDishModel> dishes;
  final int page;
  final int limit;

  RestaurantDishesResponse({
    required this.dishes,
    required this.page,
    required this.limit,
  });

  factory RestaurantDishesResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantDishesResponse(
      dishes: (json['dishes'] as List? ?? const [])
          .map(
            (item) => RestaurantDishModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}

// Represents an individual dish returned by the restaurant dishes endpoint.
class RestaurantDishModel {
  final String id;
  final String restaurantId;
  final String name;
  final String? photoUrl;
  final int priceCents;
  final double avgRating;
  final int reviewCount;
  final bool isSaved;
  final DateTime createdAt;

  RestaurantDishModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.photoUrl,
    required this.priceCents,
    required this.avgRating,
    required this.reviewCount,
    required this.isSaved,
    required this.createdAt,
  });

  factory RestaurantDishModel.fromJson(Map<String, dynamic> json) {
    return RestaurantDishModel(
      id: (json['id'] ?? '').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      photoUrl: json['photoUrl'] as String?,
      priceCents: (json['priceCents'] as num?)?.toInt() ?? 0,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isSaved: json['isSaved'] == true,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
