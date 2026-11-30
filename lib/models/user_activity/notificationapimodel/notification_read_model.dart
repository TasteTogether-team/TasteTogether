class NotificationReadModel {
  final bool read;

  NotificationReadModel({
    required this.read,
  });

  factory NotificationReadModel.fromJson(Map<String, dynamic> json) {
    return NotificationReadModel(
      read: json['read'] as bool,
    );
  }
}
