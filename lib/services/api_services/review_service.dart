

import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class ReviewService {
  Future<ReviewModel> createReview({
    required String restaurantId,
    required String dishId,
    required int rating,
    required String text,
    String? photoUrl,
  }) async {
    final response = await ApiClient.post(
      ApiEndpoints.reviews,
      body: {
        'restaurantId': restaurantId,
        'dishId': dishId,
        'rating': rating,
        'text': text,
        'photoUrl': photoUrl,
      },
    );

    return ReviewModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<ReviewModel> getReview(String reviewId) async {
    final response = await ApiClient.get(
      ApiEndpoints.reviewById(reviewId),
    );

    return ReviewModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<ReviewLikeModel> likeReview(String reviewId) async {
    final response = await ApiClient.post(
      ApiEndpoints.likeReview(reviewId),
    );

    return ReviewLikeModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<ReviewLikeModel> unlikeReview(String reviewId) async {
    final response = await ApiClient.delete(
      ApiEndpoints.likeReview(reviewId),
    );

    return ReviewLikeModel.fromJson(
      Map<String, dynamic>.from(response),
    );
  }

  Future<void> deleteReview(String reviewId) async {
    await ApiClient.delete(
      ApiEndpoints.reviewById(reviewId),
    );
  }
}
