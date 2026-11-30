// ignore_for_file: deprecated_member_use
import 'package:tastetogether/models/main_application/dishesapimodels/dish_reviews_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_reviews_model.dart';

class Review {
  const Review({
    required this.id,
    required this.username,
    required this.initials,
    required this.date,
    required this.rating,
    required this.text,
    this.avatarStyle = 0,
    this.avatarColor,
    this.photoLabel,
    this.photoUrl,
  });

  final String id;
  final String username;
  final String initials;

  final String date;
  final int rating;
  final String text;

  final int avatarStyle;

  final String? avatarColor;
  final String? photoLabel;
  final String? photoUrl;

  static const List<String> monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String formatDate(DateTime d) {
    final local = d.toLocal();
    return '${local.day} ${monthNames[local.month - 1]} ${local.year}';
  }

  static String buildInitials(String fullName, String username) {
    final source = fullName.trim().isNotEmpty ? fullName : username;
    final parts = source.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  factory Review.fromDishReview(DishReviewModel r) => Review(
    id: r.id,
    username: r.author.username,
    initials: buildInitials(r.author.fullName, r.author.username),
    date: formatDate(r.createdAt),
    rating: r.rating,
    text: r.text,
    avatarColor: r.author.avatarColor.isEmpty ? null : r.author.avatarColor,
    photoUrl: r.photoUrl,
  );

  factory Review.fromRestaurantReview(RestaurantReviewModel r) => Review(
    id: r.id,
    username: r.author.username,
    initials: buildInitials(r.author.fullName, r.author.username),
    date: formatDate(r.createdAt),
    rating: r.rating,
    text: r.text,
    avatarColor: r.author.avatarColor.isEmpty ? null : r.author.avatarColor,
    photoUrl: r.photoUrl,
  );
}
