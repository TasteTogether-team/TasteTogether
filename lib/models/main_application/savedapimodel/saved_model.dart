
/// GET /api/saved?type=all&page=1&limit=20
class SavedItemsResponse {
  final List<SavedItemModel> items;
  final int page;
  final int limit;

  const SavedItemsResponse({
    required this.items,
    required this.page,
    required this.limit,
  });

  factory SavedItemsResponse.fromJson(Map<String, dynamic> json) {
    final list = json['items'] as List? ?? const [];

    return SavedItemsResponse(
      items: list
          .map((item) => SavedItemModel.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}

/// Represents one saved restaurant or dish.
class SavedItemModel {
  final String type;
  final DateTime? savedAt;
  final SavedRestaurantModel? restaurant;
  final SavedDishModel? dish;

  const SavedItemModel({
    required this.type,
    this.savedAt,
    this.restaurant,
    this.dish,
  });

  factory SavedItemModel.fromJson(Map<String, dynamic> json) {
    return SavedItemModel(
      type: json['type'] ?? '',
      savedAt: DateTime.tryParse('${json['savedAt'] ?? ''}'),
      restaurant: json['restaurant'] == null
          ? null
          : SavedRestaurantModel.fromJson(
              json['restaurant'] as Map<String, dynamic>,
            ),
      dish: json['dish'] == null
          ? null
          : SavedDishModel.fromJson(
              json['dish'] as Map<String, dynamic>,
            ),
    );
  }
}

/// Saved restaurant details returned by the Saved API.
class SavedRestaurantModel {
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

  const SavedRestaurantModel({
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

  factory SavedRestaurantModel.fromJson(Map<String, dynamic> json) {
    return SavedRestaurantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      cuisine: json['cuisine'] ?? '',
      neighborhood: json['neighborhood'] ?? '',
      address: json['address'] ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      photoUrl: json['photoUrl'] as String?,
      description: json['description'] ?? '',
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isSaved: json['isSaved'] ?? false,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
    );
  }
}

/// Saved dish details returned by the Saved API.
class SavedDishModel {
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

  const SavedDishModel({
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

  factory SavedDishModel.fromJson(Map<String, dynamic> json) {
    return SavedDishModel(
      id: json['id'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photoUrl'] as String?,
      priceCents: (json['priceCents'] as num?)?.toInt() ?? 0,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isSaved: json['isSaved'] ?? false,
      restaurantName: json['restaurantName'] ?? '',
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
    );
  }
}
