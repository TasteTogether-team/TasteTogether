class CommentLikeModel {
  final bool liked;
  final int likeCount;

  CommentLikeModel({
    required this.liked,
    required this.likeCount,
  });

  factory CommentLikeModel.fromJson(Map<String, dynamic> json) {
    return CommentLikeModel(
      liked: json['liked'] as bool,
      likeCount: json['likeCount'] as int,
    );
  }
}
