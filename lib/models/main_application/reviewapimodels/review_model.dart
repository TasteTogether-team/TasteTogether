
class ReviewModel {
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
  final ReviewAuthorModel author;
  final ReviewRestaurantModel restaurant;
  final ReviewDishModel dish;

  ReviewModel({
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
    required this.restaurant,
    required this.dish,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      restaurantId: json['restaurantId'] ?? '',
      dishId: json['dishId'] ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      text: json['text'] ?? '',
      photoUrl: json['photoUrl'],
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      isLiked: json['isLiked'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      author: ReviewAuthorModel.fromJson(json['author'] ?? {}),
      restaurant: ReviewRestaurantModel.fromJson(json['restaurant'] ?? {}),
      dish: ReviewDishModel.fromJson(json['dish'] ?? {}),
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
      'restaurant': restaurant.toJson(),
      'dish': dish.toJson(),
    };
  }
}

class ReviewAuthorModel {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String avatarColor;

  ReviewAuthorModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.avatarUrl,
    required this.avatarColor,
  });

  factory ReviewAuthorModel.fromJson(Map<String, dynamic> json) {
    return ReviewAuthorModel(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      username: json['username'] ?? '',
      avatarUrl: json['avatarUrl'],
      avatarColor: json['avatarColor'] ?? '',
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

class ReviewRestaurantModel {
  final String id;
  final String name;
  final String? photoUrl;

  ReviewRestaurantModel({
    required this.id,
    required this.name,
    this.photoUrl,
  });

  factory ReviewRestaurantModel.fromJson(Map<String, dynamic> json) {
    return ReviewRestaurantModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      photoUrl: json['photoUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'photoUrl': photoUrl,
    };
  }
}

class ReviewDishModel {
  final String id;
  final String name;

  ReviewDishModel({
    required this.id,
    required this.name,
  });

  factory ReviewDishModel.fromJson(Map<String, dynamic> json) {
    return ReviewDishModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class ReviewLikeModel {
  final bool liked;
  final int likeCount;

  ReviewLikeModel({
    required this.liked,
    required this.likeCount,
  });

  factory ReviewLikeModel.fromJson(Map<String, dynamic> json) {
    return ReviewLikeModel(
      liked: json['liked'] ?? false,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'liked': liked,
      'likeCount': likeCount,
    };
  }
}
