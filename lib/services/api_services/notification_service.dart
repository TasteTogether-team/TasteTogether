
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_pref_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_read_model.dart';
import 'package:tastetogether/services/api/api_client.dart';

class NotificationsService {
  static const String _notificationsEndpoint = '/api/notifications';
  static const String _preferencesEndpoint = '/api/notifications/prefs';

  // 1. GET List Notifications
  Future<NotificationsResponseModel> getNotifications() async {
    final response = await ApiClient.get(_notificationsEndpoint);

    return NotificationsResponseModel.fromJson(
      response as Map<String, dynamic>,
    );
  }

  // 2. POST Mark One Notification as Read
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

  // 3. POST Mark All Notifications as Read
  Future<void> markAllNotificationsAsRead() async {
    await ApiClient.post(
      '$_notificationsEndpoint/read-all',
    );
  }

  // 4. GET Notification Preferences
  Future<NotificationPreferencesModel> getNotificationPreferences() async {
    final response = await ApiClient.get(_preferencesEndpoint);

    return NotificationPreferencesModel.fromJson(
      response as Map<String, dynamic>,
    );
  }

  // 5. PATCH Update Notification Preferences
  Future<NotificationPreferencesModel> updateNotificationPreferences({
    required Map<String, dynamic> body,
  }) async {
    final response = await ApiClient.patch(
      _preferencesEndpoint,
      body: body,
    );

    return NotificationPreferencesModel.fromJson(
      response as Map<String, dynamic>,
    );
  }
}
