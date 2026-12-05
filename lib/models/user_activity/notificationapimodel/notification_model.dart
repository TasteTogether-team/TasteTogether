
class NotificationsResponseModel {
  final List<NotificationModel> newNotifications;
  final List<NotificationModel> earlier;

  NotificationsResponseModel({
    required this.newNotifications,
    required this.earlier,
  });

  factory NotificationsResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationsResponseModel(
      newNotifications: (json['new'] as List<dynamic>?)
              ?.map((item) => NotificationModel.fromJson(
                    item as Map<String, dynamic>,
                  ))
              .toList() ??
          [],
      earlier: (json['earlier'] as List<dynamic>?)
              ?.map((item) => NotificationModel.fromJson(
                    item as Map<String, dynamic>,
                  ))
              .toList() ??
          [],
    );
  }
}

class NotificationModel {
  final String id;
  final String type;
  final String targetType;
  final String targetId;
  final bool read;
  final DateTime createdAt;
  final NotificationActorModel actor;

  NotificationModel({
    required this.id,
    required this.type,
    required this.targetType,
    required this.targetId,
    required this.read,
    required this.createdAt,
    required this.actor,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      type: json['type'] as String,
      targetType: json['targetType'] as String,
      targetId: json['targetId'] as String,
      read: json['read'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      actor: NotificationActorModel.fromJson(
        json['actor'] as Map<String, dynamic>,
      ),
    );
  }
}

class NotificationActorModel {
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String? avatarColor;

  NotificationActorModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.avatarUrl,
    this.avatarColor,
  });

  factory NotificationActorModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return NotificationActorModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      avatarColor: json['avatarColor'] as String?,
    );
  }
}



