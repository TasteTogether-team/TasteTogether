
class DishDetailsModel {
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
  final DishRestaurantModel restaurant;
  final DishRatingDistributionModel ratingDistribution;

  DishDetailsModel({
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
    required this.restaurant,
    required this.ratingDistribution,
  });

  factory DishDetailsModel.fromJson(Map<String, dynamic> json) {
    return DishDetailsModel(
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
      restaurant: DishRestaurantModel.fromJson(
        ((json['restaurant'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{}),
      ),
      ratingDistribution: DishRatingDistributionModel.fromJson(
        ((json['ratingDistribution'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{}),
      ),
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
      'restaurant': restaurant.toJson(),
      'ratingDistribution': ratingDistribution.toJson(),
    };
  }
}

class DishRestaurantModel {
  final String id;
  final String name;

  DishRestaurantModel({
    required this.id,
    required this.name,
  });

  factory DishRestaurantModel.fromJson(Map<String, dynamic> json) {
    return DishRestaurantModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class DishRatingDistributionModel {
  final int oneStar;
  final int twoStars;
  final int threeStars;
  final int fourStars;
  final int fiveStars;

  DishRatingDistributionModel({
    required this.oneStar,
    required this.twoStars,
    required this.threeStars,
    required this.fourStars,
    required this.fiveStars,
  });

  factory DishRatingDistributionModel.fromJson(Map<String, dynamic> json) {
    return DishRatingDistributionModel(
      oneStar: (json['1'] as num?)?.toInt() ?? 0,
      twoStars: (json['2'] as num?)?.toInt() ?? 0,
      threeStars: (json['3'] as num?)?.toInt() ?? 0,
      fourStars: (json['4'] as num?)?.toInt() ?? 0,
      fiveStars: (json['5'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '1': oneStar,
      '2': twoStars,
      '3': threeStars,
      '4': fourStars,
      '5': fiveStars,
    };
  }
}
