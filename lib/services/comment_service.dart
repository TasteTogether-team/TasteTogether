import 'package:tastetogether/models/comment_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';
import 'package:tastetogether/services/api/api_exception.dart';

/// Comments ke API calls: list, add, reply, like / unlike, delete.
class CommentService {
  Map<String, dynamic> asMap(dynamic json) {
    if (json is Map) return json.cast<String, dynamic>();
    throw ApiException('Server ka jawab samajh nahi aaya. Dobara try karein.');
  }

  /// GET /api/reviews/{reviewId}/comments  ->  { comments: [...] } (ya seedha list)
  /// Replies parent ke andar `replies` mein aayen, ya flat list mein `parentId`
  /// ke saath: dono surat mein yahan nested ban jati hain.
  Future<List<Comment>> getComments(
    String reviewId, {
    String authorId = '',
  }) async {
    final json = await ApiClient.get(ApiEndpoints.reviewComments(reviewId));
    final raw = json is List ? json : (json is Map ? json['comments'] : null);

    final all = (raw as List? ?? const [])
        .map((e) => Comment.fromJson(
              (e as Map).cast<String, dynamic>(),
              authorId: authorId,
            ))
        .toList();

    final topLevel = <Comment>[];
    final repliesOf = <String, List<Comment>>{};
    for (final c in all) {
      if (c.parentId == null) {
        topLevel.add(c);
      } else {
        repliesOf.putIfAbsent(c.parentId!, () => []).add(c);
      }
    }
    return [
      for (final c in topLevel)
        if (repliesOf.containsKey(c.id))
          c.copyWith(replies: [...c.replies, ...repliesOf[c.id]!])
        else
          c,
    ];
  }

  /// POST /api/reviews/{reviewId}/comments  body: { text }
  /// Reply ke liye body mein `parentId` bhi jata hai.
  /// Response: naya comment (seedha ya { comment: {...} }).
  Future<Comment> addComment(
    String reviewId, {
    required String text,
    String? parentId,
    String authorId = '',
  }) async {
    final json = asMap(
      await ApiClient.post(
        ApiEndpoints.reviewComments(reviewId),
        body: {'text': text, if (parentId != null) 'parentId': parentId},
      ),
    );
    final data = json['comment'] is Map ? asMap(json['comment']) : json;
    return Comment.fromJson(data, authorId: authorId);
  }

  /// POST /api/comments/{id}/like
  Future<void> likeComment(String id) async {
    await ApiClient.post(ApiEndpoints.commentLike(id));
  }

  /// DELETE /api/comments/{id}/like
  Future<void> unlikeComment(String id) async {
    await ApiClient.delete(ApiEndpoints.commentLike(id));
  }

  /// DELETE /api/comments/{id}
  Future<void> deleteComment(String id) async {
    await ApiClient.delete(ApiEndpoints.comment(id));
  }
}
