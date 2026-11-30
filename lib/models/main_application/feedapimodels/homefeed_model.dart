
class HomeFeedResponse {
  final List<HomeFeedReviewModel> reviews;
  final int page;
  final int limit;
  final String tab;

  HomeFeedResponse({
    required this.reviews,
    required this.page,
    required this.limit,
    required this.tab,
  });

  factory HomeFeedResponse.fromJson(Map<String, dynamic> json) {
    return HomeFeedResponse(
      reviews: (json['reviews'] as List? ?? [])
          .map((e) => HomeFeedReviewModel.fromJson(
              e as Map<String, dynamic>))
          .toList(),
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      tab: json['tab'] ?? '',
    );
  }
}

class HomeFeedReviewModel {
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
  final DateTime? createdAt;
  final HomeFeedAuthorModel author;
  final HomeFeedRestaurantModel restaurant;
  final HomeFeedDishModel? dish;

  HomeFeedReviewModel({
    required this.id,
    required this.userId,
    required this.restaurantId,
    this.dishId,
    required this.rating,
    required this.text,
    this.photoUrl,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
    this.createdAt,
    required this.author,
    required this.restaurant,
    this.dish,
  });

  factory HomeFeedReviewModel.fromJson(Map<String, dynamic> json) {
    return HomeFeedReviewModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      dishId: json['dishId'],
      rating: json['rating'] ?? 0,
      text: json['text'] ?? '',
      photoUrl: json['photoUrl'],
      likeCount: json['likeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      author: HomeFeedAuthorModel.fromJson(
          json['author'] as Map<String, dynamic>),
      restaurant: HomeFeedRestaurantModel.fromJson(
          json['restaurant'] as Map<String, dynamic>),
      dish: json['dish'] != null
          ? HomeFeedDishModel.fromJson(
              json['dish'] as Map<String, dynamic>)
          : null,
    );
  }
}

class HomeFeedAuthorModel {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String avatarColor;

  HomeFeedAuthorModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.avatarUrl,
    required this.avatarColor,
  });

  factory HomeFeedAuthorModel.fromJson(Map<String, dynamic> json) {
    return HomeFeedAuthorModel(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      username: json['username'] ?? '',
      avatarUrl: json['avatarUrl'],
      avatarColor: json['avatarColor'] ?? '',
    );
  }
}

class HomeFeedRestaurantModel {
  final String id;
  final String name;
  final String? photoUrl;

  HomeFeedRestaurantModel({
    required this.id,
    required this.name,
    this.photoUrl,
  });

  factory HomeFeedRestaurantModel.fromJson(Map<String, dynamic> json) {
    return HomeFeedRestaurantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photoUrl'],
    );
  }
}

class HomeFeedDishModel {
  final String id;
  final String name;

  HomeFeedDishModel({
    required this.id,
    required this.name,
  });

  factory HomeFeedDishModel.fromJson(Map<String, dynamic> json) {
    return HomeFeedDishModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }
}
