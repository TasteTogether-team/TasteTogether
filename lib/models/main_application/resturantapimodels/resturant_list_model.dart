
class RestaurantListResponse {
  final List<RestaurantListItem> restaurants;
  final int page;
  final int limit;

  RestaurantListResponse({
    required this.restaurants,
    required this.page,
    required this.limit,
  });

  factory RestaurantListResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantListResponse(
      restaurants: (json['restaurants'] as List? ?? const [])
          .map(
            (item) => RestaurantListItem.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}

class RestaurantListItem {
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
  final double? distanceKm;

  RestaurantListItem({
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
    required this.distanceKm,
  });

  factory RestaurantListItem.fromJson(Map<String, dynamic> json) {
    return RestaurantListItem(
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
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}
