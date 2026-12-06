
class RestaurantReviewsResponse {
  final List<RestaurantReviewModel> reviews;
  final int page;
  final int limit;

  RestaurantReviewsResponse({
    required this.reviews,
    required this.page,
    required this.limit,
  });

  factory RestaurantReviewsResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantReviewsResponse(
      reviews: (json['reviews'] as List? ?? const [])
          .map(
            (item) => RestaurantReviewModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }
}

// Represents an individual restaurant review.
class RestaurantReviewModel {
  final String id;
  final String userId;
  final String restaurantId;
  final String? dishId;
  final int rating;
  final String text;
  final String? photoUrl;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final DateTime createdAt;
  final RestaurantReviewAuthorModel author;
  final RestaurantReviewDishModel? dish;

  RestaurantReviewModel({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.dishId,
    required this.rating,
    required this.text,
    required this.photoUrl,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
    required this.createdAt,
    required this.author,
    required this.dish,
  });

  factory RestaurantReviewModel.fromJson(Map<String, dynamic> json) {
    return RestaurantReviewModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
      dishId: json['dishId'] as String?,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      text: (json['text'] ?? '').toString(),
      photoUrl: json['photoUrl'] as String?,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      isLiked: json['isLiked'] == true,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      author: RestaurantReviewAuthorModel.fromJson(
        ((json['author'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{}),
      ),
      dish: json['dish'] == null
          ? null
          : RestaurantReviewDishModel.fromJson(
              json['dish'] as Map<String, dynamic>,
            ),
    );
  }
}

// Represents the author information nested inside a restaurant review.
class RestaurantReviewAuthorModel {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String avatarColor;

  RestaurantReviewAuthorModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.avatarUrl,
    required this.avatarColor,
  });

  factory RestaurantReviewAuthorModel.fromJson(Map<String, dynamic> json) {
    return RestaurantReviewAuthorModel(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      avatarUrl: json['avatarUrl'] as String?,
      avatarColor: (json['avatarColor'] ?? '').toString(),
    );
  }
}

// Represents the optional dish information nested inside a restaurant review.
class RestaurantReviewDishModel {
  final String id;
  final String name;

  RestaurantReviewDishModel({
    required this.id,
    required this.name,
  });

  factory RestaurantReviewDishModel.fromJson(Map<String, dynamic> json) {
    return RestaurantReviewDishModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }
}
