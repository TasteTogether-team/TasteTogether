import 'package:tastetogether/models/post_models.dart';
import 'package:tastetogether/models/review_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

/// Review ke API calls: create, list, like / unlike, delete.
/// Sirf endpoint + body + model: koi UI ya state nahi.
class ReviewService {
  /// POST /api/reviews  ->  naya review (kabhi seedha, kabhi { review: {...} })
  Future<void> createReview(NewReview review) async {
    await ApiClient.post(ApiEndpoints.reviews, body: review.toJson());
  }

  /// GET /api/reviews?...  ->  { reviews: [...] } (ya seedha list)
  /// [query] mein koi bhi filter ja sakta hai (page, limit, userId, ...).
  Future<List<Post>> getReviews({Map<String, String>? query}) async {
    final json = await ApiClient.get(ApiEndpoints.reviews, query: query);
    final list = json is List ? json : (json is Map ? json['reviews'] : null);
    return (list as List? ?? const [])
        .map((e) => Post.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  /// POST /api/reviews/{id}/like
  Future<void> likeReview(String id) async {
    await ApiClient.post(ApiEndpoints.reviewLike(id));
  }

  /// DELETE /api/reviews/{id}/like
  Future<void> unlikeReview(String id) async {
    await ApiClient.delete(ApiEndpoints.reviewLike(id));
  }

  /// DELETE /api/reviews/{id}
  Future<void> deleteReview(String id) async {
    await ApiClient.delete(ApiEndpoints.review(id));
  }
}
