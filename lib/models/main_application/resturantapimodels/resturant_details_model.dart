
class RestaurantDetailsModel {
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
  final DateTime createdAt;
  final List<PopularDishModel> popularDishes;

  RestaurantDetailsModel({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.neighborhood,
    required this.address,
    required this.lat,
    required this.lng,
    required this.photoUrl,
    required this.description,
    required this.avgRating,
    required this.reviewCount,
    required this.isSaved,
    required this.createdAt,
    required this.popularDishes,
  });

  factory RestaurantDetailsModel.fromJson(Map<String, dynamic> json) {
    return RestaurantDetailsModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      cuisine: (json['cuisine'] ?? '').toString(),
      neighborhood: (json['neighborhood'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      photoUrl: json['photoUrl'] as String?,
      description: (json['description'] ?? '').toString(),
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isSaved: json['isSaved'] == true,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      popularDishes: (json['popularDishes'] as List? ?? const [])
          .map(
            (item) => PopularDishModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

// Represents a popular dish included in the restaurant details response.
class PopularDishModel {
  final String id;
  final String restaurantId;
  final String name;
  final String? photoUrl;
  final int priceCents;
  final double avgRating;
  final int reviewCount;
  final bool isSaved;
  final DateTime createdAt;

  PopularDishModel({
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

  factory PopularDishModel.fromJson(Map<String, dynamic> json) {
    return PopularDishModel(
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
