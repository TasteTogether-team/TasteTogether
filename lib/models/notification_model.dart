// ignore_for_file: deprecated_member_use
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/utils/helpers.dart';
import 'package:tastetogether/widgets/common/user_avatar.dart';

class AppNotification {
  final String id;
  final String username;
  final String initials;

  /// UserAvatar ka style: 0 = sand, 1 = terracotta, 2 = charcoal
  final int avatarStyle;

  /// username ke baad ka text, e.g. "liked your review of Miso Ramen."
  final String message;
  final String timeAgo;
  final bool isUnread;

  /// review/photo wali notification mein chhota thumbnail dikhta hai
  final bool hasThumbnail;

  // API se aane wali extra cheezein
  /// "like" | "comment" | "follow" | "save" (backend jo bheje)
  final String type;
  final String? reviewId;
  final String? actorId;
  final String? avatarColor; // "#C96E5E"

  const AppNotification({
    required this.id,
    required this.username,
    required this.initials,
    this.avatarStyle = 0,
    required this.message,
    required this.timeAgo,
    this.isUnread = false,
    this.hasThumbnail = true,
    this.type = '',
    this.reviewId,
    this.actorId,
    this.avatarColor,
  });

  AppNotification copyWith({bool? isUnread}) => AppNotification(
    id: id,
    username: username,
    initials: initials,
    avatarStyle: avatarStyle,
    message: message,
    timeAgo: timeAgo,
    isUnread: isUnread ?? this.isUnread,
    hasThumbnail: hasThumbnail,
    type: type,
    reviewId: reviewId,
    actorId: actorId,
    avatarColor: avatarColor,
  );

  bool get isFollow => type == 'follow' || type == 'follows';

  /// Notifications API ka ek item. Backend ke naam thore alag ho sakte hain,
  /// is liye kayi common naam try hote hain (actor / author / fromUser).
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> map(dynamic v) =>
        v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

    final actor = map(json['actor'] ?? json['fromUser'] ?? json['author']);
    final review = map(json['review']);
    final restaurant = map(review['restaurant'] ?? json['restaurant']);
    final dish = map(review['dish'] ?? json['dish']);

    final fullName = (actor['fullName'] ?? '').toString();
    final username = (actor['username'] ?? json['username'] ?? '').toString();
    final type = (json['type'] ?? '').toString().toLowerCase();

    // isRead / read / readAt: jo bhi backend bheje
    bool isRead;
    if (json['isRead'] is bool) {
      isRead = json['isRead'] as bool;
    } else if (json['read'] is bool) {
      isRead = json['read'] as bool;
    } else if (json.containsKey('readAt')) {
      isRead = json['readAt'] != null;
    } else {
      isRead = false;
    }

    final reviewId = (json['reviewId'] ?? review['id'])?.toString();
    final target = (dish['name'] ?? restaurant['name'] ?? '').toString();

    return AppNotification(
      id: (json['id'] ?? json['_id']).toString(),
      username: username,
      initials: UserAvatar.initialsOf(fullName.isNotEmpty ? fullName : username),
      message: _message(json, type, target),
      timeAgo: formatTimeAgo(json['createdAt']?.toString()),
      isUnread: !isRead,
      hasThumbnail: type != 'follow' && type != 'follows',
      type: type,
      reviewId: reviewId == null || reviewId.isEmpty ? null : reviewId,
      actorId: (json['actorId'] ?? actor['id'])?.toString(),
      avatarColor: actor['avatarColor'] as String?,
    );
  }

  /// Backend ne `message` bheja to wohi, warna type se bana lo.
  static String _message(Map<String, dynamic> json, String type, String target) {
    final fromServer = json['message'] ?? json['body'];
    if (fromServer != null && '$fromServer'.trim().isNotEmpty) {
      return '$fromServer';
    }
    final onTarget = target.isEmpty ? 'your review' : 'your review of $target';
    switch (type) {
      case 'like':
      case 'likes':
        return 'liked $onTarget.';
      case 'save':
      case 'saves':
        return 'saved $onTarget.';
      case 'follow':
      case 'follows':
        return 'started following you.';
      case 'comment':
      case 'comments':
        final text = (json['commentText'] ?? json['text'] ?? '').toString();
        return text.isEmpty
            ? 'commented on $onTarget.'
            : 'commented: "$text"';
      default:
        return 'sent you a notification.';
    }
  }
}

/// GET / PATCH /api/notifications/prefs
/// Dono shakal chalti hain: { pushPrefs: {...}, emailPrefs: {...} } ya seedha flat keys.
class NotificationPrefs {
  const NotificationPrefs({
    this.push = const PushPrefs(),
    this.email = const EmailPrefs(),
  });

  final PushPrefs push;
  final EmailPrefs email;

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) {
    return NotificationPrefs(
      push: PushPrefs.fromJson(json['pushPrefs'] ?? json['push'] ?? json),
      email: EmailPrefs.fromJson(json['emailPrefs'] ?? json['email'] ?? json),
    );
  }
}
