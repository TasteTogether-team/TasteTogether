
class SearchResponseModel {
  final List<SearchRestaurantModel> restaurants;
  final List<SearchDishModel> dishes;

  const SearchResponseModel({
    required this.restaurants,
    required this.dishes,
  });

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) {
    return SearchResponseModel(
      restaurants: (json['restaurants'] as List? ?? [])
          .map((item) => SearchRestaurantModel.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList(),
      dishes: (json['dishes'] as List? ?? [])
          .map((item) => SearchDishModel.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList(),
    );
  }
}

class SearchRestaurantModel {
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

  const SearchRestaurantModel({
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

  factory SearchRestaurantModel.fromJson(Map<String, dynamic> json) {
    return SearchRestaurantModel(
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

class SearchDishModel {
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

  const SearchDishModel({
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

  factory SearchDishModel.fromJson(Map<String, dynamic> json) {
    return SearchDishModel(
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
