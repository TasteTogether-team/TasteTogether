
class TrendingDishesResponse {
  final List<TrendingDishModel> dishes;
  final int page;
  final int limit;

  TrendingDishesResponse({
    required this.dishes,
    required this.page,
    required this.limit,
  });

  factory TrendingDishesResponse.fromJson(Map<String, dynamic> json) {
    return TrendingDishesResponse(
      dishes: (json['dishes'] as List? ?? const [])
          .map(
            (dish) => TrendingDishModel.fromJson(
              dish as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dishes': dishes.map((dish) => dish.toJson()).toList(),
      'page': page,
      'limit': limit,
    };
  }
}

class TrendingDishModel {
  final String id;
  final String restaurantId;
  final String name;
  final String? photoUrl;
  final int priceCents;
  final double avgRating;
  final int reviewCount;
  final bool isSaved;
  final String restaurantName;
  final DateTime createdAt;

  TrendingDishModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.photoUrl,
    required this.priceCents,
    required this.avgRating,
    required this.reviewCount,
    required this.isSaved,
    required this.restaurantName,
    required this.createdAt,
  });

  factory TrendingDishModel.fromJson(Map<String, dynamic> json) {
    return TrendingDishModel(
      id: (json['id'] ?? '').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      photoUrl: json['photoUrl'] as String?,
      priceCents: (json['priceCents'] as num?)?.toInt() ?? 0,
      avgRating: (json['avgRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isSaved: json['isSaved'] == true,
      restaurantName: (json['restaurantName'] ?? '').toString(),
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'photoUrl': photoUrl,
      'priceCents': priceCents,
      'avgRating': avgRating,
      'reviewCount': reviewCount,
      'isSaved': isSaved,
      'restaurantName': restaurantName,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
