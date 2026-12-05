import 'package:tastetogether/models/main_application/commentsapimodel/comment_add_model.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_like_model.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class CommentsService {
  // 1. GET List Comments
  Future<CommentsResponseModel> getComments(String reviewId) async {
    final response = await ApiClient.get(ApiEndpoints.reviewComments(reviewId));

    return CommentsResponseModel.fromJson(response as Map<String, dynamic>);
  }

  // 2. POST Add Comment / Add Reply
  Future<AddCommentResponseModel> addComment({
    required String reviewId,
    required String text,
    String? parentCommentId,
  }) async {
    final body = <String, dynamic>{
      'text': text,
      'parentCommentId': ?parentCommentId,
    };

    final response = await ApiClient.post(
      ApiEndpoints.reviewComments(reviewId),
      body: body,
    );

    return AddCommentResponseModel.fromJson(response as Map<String, dynamic>);
  }

  // 3. POST Like Comment
  Future<CommentLikeModel> likeComment(String commentId) async {
    final response = await ApiClient.post(ApiEndpoints.likeComment(commentId));

    return CommentLikeModel.fromJson(response as Map<String, dynamic>);
  }

  // 4. DELETE Unlike Comment
  Future<CommentLikeModel> unlikeComment(String commentId) async {
    final response = await ApiClient.delete(
      ApiEndpoints.likeComment(commentId),
    );

    return CommentLikeModel.fromJson(response as Map<String, dynamic>);
  }

  // 5. DELETE Comment
  Future<void> deleteComment(String commentId) async {
    await ApiClient.delete(ApiEndpoints.commentById(commentId));
  }
}
