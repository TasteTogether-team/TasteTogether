import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_model.dart';
import 'package:tastetogether/utils/helpers.dart';


class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.targetType,
    required this.targetId,
    required this.actorId,
    required this.username,
    required this.initials,
    required this.message,
    required this.timeAgo,
    required this.isUnread,
    this.avatarColor,
    this.avatarUrl,
    this.thumbnailUrl,
  });

  final String id;
  final String type;
  final String targetType;
  final String targetId;

  /// Jis user ne like / comment / save / follow kiya
  final String actorId;
  final String username;
  final String initials;

  /// Username ke baad ka hissa: "liked your review."
  final String message;
  final String timeAgo;
  final bool isUnread;

  /// "#C96E5E" jaisa hex
  final String? avatarColor;
  final String? avatarUrl;

  /// Review ki photoUrl (GET /api/reviews/{id}); null ho to placeholder
  final String? thumbnailUrl;

  bool get isFollow => type.toLowerCase().contains('follow');

  /// Follow ki notification mein review ki photo nahi hoti
  bool get hasThumbnail => !isFollow;

  /// like / comment / save kisi review ke baare mein hain (targetId = review id)
  bool get isAboutReview =>
      !isFollow && targetType.toLowerCase() == 'review' && targetId.isNotEmpty;

  factory AppNotification.fromApi(NotificationModel n, {ReviewModel? review}) {
    final actor = n.actor;
    final source = actor.fullName.trim().isNotEmpty
        ? actor.fullName
        : actor.username;
    final parts = source
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty);
    final initials = parts.isEmpty
        ? '?'
        : parts.take(2).map((p) => p[0].toUpperCase()).join();

    final t = n.type.toLowerCase();
    // review mil jaye to "... your review of Skillet Biscuit."
    final dish = review?.dish.name.trim() ?? '';
    final of = dish.isEmpty ? '' : ' of $dish';
    final String message;
    if (t.contains('follow')) {
      message = 'started following you.';
    } else if (t.contains('comment')) {
      message = 'commented on your review$of.';
    } else if (t.contains('like')) {
      message = 'liked your review$of.';
    } else if (t.contains('save')) {
      message = 'saved your review$of.';
    } else {
      message = 'sent you a notification.';
    }

    return AppNotification(
      id: n.id,
      type: n.type,
      targetType: n.targetType,
      targetId: n.targetId,
      actorId: actor.id,
      username: actor.username,
      initials: initials,
      message: message,
      timeAgo: formatTimeAgo(n.createdAt.toIso8601String()),
      isUnread: !n.read,
      avatarColor: actor.avatarColor,
      avatarUrl: actor.avatarUrl,
      thumbnailUrl: review?.photoUrl,
    );
  }
}
