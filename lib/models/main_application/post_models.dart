import 'package:tastetogether/models/main_application/feedapimodels/homefeed_model.dart';
import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/utils/helpers.dart';

/// Home feed ki ek post (review). API ki HomeFeedReviewModel ya ReviewModel se banti hai.
/// Like API se hai (ReviewService). Bookmark us post ki dish ko save karta hai (DishService).
class Post {
  const Post({
    required this.id,
    required this.userId,
    required this.username,
    required this.initials,
    required this.restaurant,
    required this.restaurantId,
    required this.timeAgo,
    required this.dishName,
    required this.rating,
    required this.review,
    required this.likes,
    required this.comments,
    this.dishId,
    this.imageUrl,
    this.avatarColor,
    this.avatarUrl,
    this.createdAt,
    this.isLiked = false,
    this.isSaved = false,
  });

  final String id;
  final String userId;
  final String username;
  final String initials;
  final String restaurant;
  final String restaurantId;
  final String? dishId;
  final String timeAgo;
  final String dishName;
  final double rating;
  final String review;
  final int likes;
  final int comments;
  final String? imageUrl;

  /// "#C96E5E" jaisa hex
  final String? avatarColor;

  /// Profile photo; null ho to initials
  final String? avatarUrl;

  /// Post ki asli date (New chip ki sorting ke liye)
  final DateTime? createdAt;
  final bool isLiked;
  final bool isSaved;

  factory Post.fromHomeFeed(HomeFeedReviewModel r) {
    final name = r.author.fullName.isNotEmpty
        ? r.author.fullName
        : r.author.username;
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((p) => p[0].toUpperCase()).join();
    return Post(
      id: r.id,
      userId: r.userId,
      username: r.author.username,
      initials: initials,
      restaurant: r.restaurant.name,
      restaurantId: r.restaurantId,
      dishId: r.dishId,
      timeAgo: formatTimeAgo(r.createdAt?.toIso8601String()),
      dishName: r.dish?.name ?? '',
      rating: r.rating.toDouble(),
      review: r.text,
      likes: r.likeCount,
      comments: r.commentCount,
      imageUrl: r.photoUrl,
      avatarColor: r.author.avatarColor,
      avatarUrl: r.author.avatarUrl,
      createdAt: r.createdAt,
      isLiked: r.isLiked,
    );
  }

  /// Ek review (GET /api/reviews/{id}) se, jaise Notifications se Comments kholne par
  factory Post.fromReview(ReviewModel r) {
    final name = r.author.fullName.isNotEmpty
        ? r.author.fullName
        : r.author.username;
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((p) => p[0].toUpperCase()).join();
    return Post(
      id: r.id,
      userId: r.userId,
      username: r.author.username,
      initials: initials,
      restaurant: r.restaurant.name,
      restaurantId: r.restaurantId,
      dishId: r.dishId.isEmpty ? null : r.dishId,
      timeAgo: formatTimeAgo(r.createdAt.toIso8601String()),
      dishName: r.dish.name,
      rating: r.rating.toDouble(),
      review: r.text,
      likes: r.likeCount,
      comments: r.commentCount,
      imageUrl: r.photoUrl,
      avatarColor: r.author.avatarColor.isEmpty ? null : r.author.avatarColor,
      avatarUrl: r.author.avatarUrl,
      createdAt: r.createdAt,
      isLiked: r.isLiked,
    );
  }

  Post copyWith({bool? isLiked, bool? isSaved, int? likes, int? comments}) =>
      Post(
    id: id,
    userId: userId,
    username: username,
    initials: initials,
    restaurant: restaurant,
    restaurantId: restaurantId,
    dishId: dishId,
    timeAgo: timeAgo,
    dishName: dishName,
    rating: rating,
    review: review,
    likes: likes ?? this.likes,
    comments: comments ?? this.comments,
    imageUrl: imageUrl,
    avatarColor: avatarColor,
    avatarUrl: avatarUrl,
    createdAt: createdAt,
    isLiked: isLiked ?? this.isLiked,
    isSaved: isSaved ?? this.isSaved,
  );
}
