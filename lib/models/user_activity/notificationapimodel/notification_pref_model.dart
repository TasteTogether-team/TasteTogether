
class NotificationPreferencesModel {
  final NotificationPushPreferences push;
  final NotificationEmailPreferences email;

  NotificationPreferencesModel({
    required this.push,
    required this.email,
  });

  factory NotificationPreferencesModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationPreferencesModel(
      push: NotificationPushPreferences.fromJson(
        json['push'] as Map<String, dynamic>,
      ),
      email: NotificationEmailPreferences.fromJson(
        json['email'] as Map<String, dynamic>,
      ),
    );
  }
}

class NotificationPushPreferences {
  final bool likes;
  final bool saves;
  final bool follows;
  final bool comments;

  NotificationPushPreferences({
    required this.likes,
    required this.saves,
    required this.follows,
    required this.comments,
  });

  factory NotificationPushPreferences.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationPushPreferences(
      likes: json['likes'] as bool,
      saves: json['saves'] as bool,
      follows: json['follows'] as bool,
      comments: json['comments'] as bool,
    );
  }
}

class NotificationEmailPreferences {
  final bool tips;
  final bool digest;

  NotificationEmailPreferences({
    required this.tips,
    required this.digest,
  });

  factory NotificationEmailPreferences.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationEmailPreferences(
      tips: json['tips'] as bool,
      digest: json['digest'] as bool,
    );
  }
}
