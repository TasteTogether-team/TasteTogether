class CommentsResponseModel {
  final List<CommentModel> comments;

  CommentsResponseModel({
    required this.comments,
  });

  factory CommentsResponseModel.fromJson(Map<String, dynamic> json) {
    return CommentsResponseModel(
      comments: (json['comments'] as List<dynamic>?)
              ?.map((item) =>
                  CommentModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class CommentModel {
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
  final List<CommentModel> replies;

  CommentModel({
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
    required this.replies,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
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
      replies: (json['replies'] as List<dynamic>?)
              ?.map((item) =>
                  CommentModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class CommentAuthorModel {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String? avatarColor;

  CommentAuthorModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.avatarUrl,
    this.avatarColor,
  });

  factory CommentAuthorModel.fromJson(Map<String, dynamic> json) {
    return CommentAuthorModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      avatarColor: json['avatarColor'] as String?,
    );
  }
}
