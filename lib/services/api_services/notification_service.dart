
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_pref_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_read_model.dart';
import 'package:tastetogether/services/api/api_client.dart';

class NotificationsService {
  static const String notificationsEndpoint = '/api/notifications';
  static const String preferencesEndpoint = '/api/notifications/prefs';

  Future<NotificationsResponseModel> getNotifications() async {
    final response = await ApiClient.get(notificationsEndpoint);

    return NotificationsResponseModel.fromJson(
      response as Map<String, dynamic>,
    );
  }

  Future<NotificationReadModel> markNotificationAsRead(
    String notificationId,
  ) async {
    final response = await ApiClient.post(
      '$_notificationsEndpoint/$notificationId/read',
    );

    return NotificationReadModel.fromJson(
      response as Map<String, dynamic>,
    );
  }

  Future<void> markAllNotificationsAsRead() async {
    await ApiClient.post(
      '$_notificationsEndpoint/read-all',
    );
  }

  Future<NotificationPreferencesModel> getNotificationPreferences() async {
    final response = await ApiClient.get(preferencesEndpoint);

    return NotificationPreferencesModel.fromJson(
      response as Map<String, dynamic>,
    );
  }

  Future<NotificationPreferencesModel> updateNotificationPreferences({
    required Map<String, dynamic> body,
  }) async {
    final response = await ApiClient.patch(
      preferencesEndpoint,
      body: body,
    );

    return NotificationPreferencesModel.fromJson(
      response as Map<String, dynamic>,
    );
  }
}
