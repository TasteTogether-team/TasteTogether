import 'package:tastetogether/models/main_application/commentsapimodel/comment_model.dart';

class AddCommentResponseModel {
  final String id;
  final String reviewId;
  final String userId;
  final String? parentCommentId;
  final String text;
  final int likeCount;
  final bool isLiked;
  final bool isAuthorReply;
  final DateTime createdAt;
  final CommentAuthorModel author;

  AddCommentResponseModel({
    required this.id,
    required this.reviewId,
    required this.userId,
    this.parentCommentId,
    required this.text,
    required this.likeCount,
    required this.isLiked,
    required this.isAuthorReply,
    required this.createdAt,
    required this.author,
  });

  factory AddCommentResponseModel.fromJson(Map<String, dynamic> json) {
    return AddCommentResponseModel(
      id: json['id'] as String,
      reviewId: json['reviewId'] as String,
      userId: json['userId'] as String,
      parentCommentId: json['parentCommentId'] as String?,
      text: json['text'] as String,
      likeCount: json['likeCount'] as int,
      isLiked: json['isLiked'] as bool,
      isAuthorReply: json['isAuthorReply'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      author: CommentAuthorModel.fromJson(
        json['author'] as Map<String, dynamic>,
      ),
    );
  }
}
