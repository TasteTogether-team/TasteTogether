
class DishReviewsResponse {
  final List<DishReviewModel> reviews;
  final int page;
  final int limit;

  DishReviewsResponse({
    required this.reviews,
    required this.page,
    required this.limit,
  });

  factory DishReviewsResponse.fromJson(Map<String, dynamic> json) {
    return DishReviewsResponse(
      reviews: (json['reviews'] as List? ?? const [])
          .map(
            (review) => DishReviewModel.fromJson(
              review as Map<String, dynamic>,
            ),
          )
          .toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reviews': reviews.map((review) => review.toJson()).toList(),
      'page': page,
      'limit': limit,
    };
  }
}

class DishReviewModel {
  final String id;
  final String userId;
  final String restaurantId;
  final String dishId;
  final int rating;
  final String text;
  final String? photoUrl;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final DateTime createdAt;
  final DishReviewAuthorModel author;

  DishReviewModel({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.dishId,
    required this.rating,
    required this.text,
    this.photoUrl,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
    required this.createdAt,
    required this.author,
  });

  factory DishReviewModel.fromJson(Map<String, dynamic> json) {
    return DishReviewModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
      dishId: (json['dishId'] ?? '').toString(),
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      text: (json['text'] ?? '').toString(),
      photoUrl: json['photoUrl'] as String?,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      isLiked: json['isLiked'] == true,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      author: DishReviewAuthorModel.fromJson(
        ((json['author'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{}),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'restaurantId': restaurantId,
      'dishId': dishId,
      'rating': rating,
      'text': text,
      'photoUrl': photoUrl,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'isLiked': isLiked,
      'createdAt': createdAt.toIso8601String(),
      'author': author.toJson(),
    };
  }
}

class DishReviewAuthorModel {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String avatarColor;

  DishReviewAuthorModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.avatarUrl,
    required this.avatarColor,
  });

  factory DishReviewAuthorModel.fromJson(Map<String, dynamic> json) {
    return DishReviewAuthorModel(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      avatarUrl: json['avatarUrl'] as String?,
      avatarColor: (json['avatarColor'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'username': username,
      'avatarUrl': avatarUrl,
      'avatarColor': avatarColor,
    };
  }
}
