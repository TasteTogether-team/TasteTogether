import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_model.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';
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
    required this.createdAt,
    required this.isUnread,
    this.dishName = '',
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

  final DateTime createdAt;

  /// Review ki dish ka naam (API data); khali ho to message mein dish nahi aata
  final String dishName;

  /// Username ke baad ka hissa: "liked your review." (language ke hisaab se har baar bante hain)
  String get message {
    final t = type.toLowerCase();
    final has = dishName.isEmpty ? 'no' : 'yes';
    if (t.contains('follow')) return l10n.notifFollowed;
    if (t.contains('comment')) return l10n.notifCommented(has, dishName);
    if (t.contains('like')) return l10n.notifLiked(has, dishName);
    if (t.contains('save')) return l10n.notifSaved(has, dishName);
    return l10n.notifGeneric;
  }

  String get timeAgo => formatTimeAgo(createdAt.toIso8601String());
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

    // review mil jaye to "... your review of Skillet Biscuit."
    final dish = review?.dish.name.trim() ?? '';

    return AppNotification(
      id: n.id,
      type: n.type,
      targetType: n.targetType,
      targetId: n.targetId,
      actorId: actor.id,
      username: actor.username,
      initials: initials,
      createdAt: n.createdAt,
      dishName: dish,
      isUnread: !n.read,
      avatarColor: actor.avatarColor,
      avatarUrl: actor.avatarUrl,
      thumbnailUrl: review?.photoUrl,
    );
  }
}
