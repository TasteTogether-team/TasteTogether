// ignore_for_file: deprecated_member_use
import 'package:tastetogether/utils/helpers.dart';
import 'package:tastetogether/widgets/common/user_avatar.dart';

class Comment {
  final String id;
  final String username;
  final String initials;
  final String text;
  final String timeAgo;
  final int likes;
  final bool isLiked;

  /// post ka author ho to "Author" badge dikhta hai
  final bool isAuthor;

  /// 0 = sand, 1 = terracotta, 2 = charcoal (avatar ka rang)
  final int avatarStyle;

  final List<Comment> replies;

  // API se aane wali extra cheezein
  final String userId; // comment likhne wale ka id (delete ka haq check karne ke liye)
  final String? parentId; // reply ho to parent comment ka id
  final String? avatarColor; // "#C96E5E"

  const Comment({
    required this.id,
    required this.username,
    required this.initials,
    required this.text,
    required this.timeAgo,
    this.likes = 0,
    this.isLiked = false,
    this.isAuthor = false,
    this.avatarStyle = 0,
    this.replies = const [],
    this.userId = '',
    this.parentId,
    this.avatarColor,
  });

  Comment copyWith({
    int? likes,
    bool? isLiked,
    bool? isAuthor,
    List<Comment>? replies,
  }) {
    return Comment(
      id: id,
      username: username,
      initials: initials,
      text: text,
      timeAgo: timeAgo,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      isAuthor: isAuthor ?? this.isAuthor,
      avatarStyle: avatarStyle,
      replies: replies ?? this.replies,
      userId: userId,
      parentId: parentId,
      avatarColor: avatarColor,
    );
  }

  /// Comments API ka ek comment:
  /// { id, text, parentId, likeCount, isLiked, createdAt,
  ///   author{id, fullName, username, avatarColor}, replies: [...] }
  /// [authorId] = review likhne wale ka id, usi ko "Author" badge milta hai.
  factory Comment.fromJson(Map<String, dynamic> json, {String authorId = ''}) {
    final author = (json['author'] as Map?)?.cast<String, dynamic>() ??
        (json['user'] as Map?)?.cast<String, dynamic>() ??
        {};
    final fullName = (author['fullName'] ?? '').toString();
    final username = (author['username'] ?? json['username'] ?? '').toString();
    final userId =
        (json['userId'] ?? author['id'] ?? author['_id'] ?? '').toString();
    final parent = json['parentId'] ?? json['parentCommentId'];

    final rawReplies = json['replies'] as List? ?? const [];

    return Comment(
      id: (json['id'] ?? json['_id']).toString(),
      username: username,
      initials: UserAvatar.initialsOf(fullName.isNotEmpty ? fullName : username),
      text: (json['text'] ?? json['content'] ?? '').toString(),
      timeAgo: formatTimeAgo(json['createdAt']?.toString()),
      likes: toIntSafe(json['likeCount'] ?? json['likes']),
      isLiked: json['isLiked'] is bool ? json['isLiked'] as bool : false,
      isAuthor: authorId.isNotEmpty && userId == authorId,
      userId: userId,
      parentId: parent == null || '$parent'.isEmpty ? null : '$parent',
      avatarColor: author['avatarColor'] as String?,
      replies: [
        for (final r in rawReplies)
          if (r is Map)
            Comment.fromJson(r.cast<String, dynamic>(), authorId: authorId),
      ],
    );
  }
}

int toIntSafe(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
