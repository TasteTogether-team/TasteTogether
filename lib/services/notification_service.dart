import 'package:tastetogether/models/notification_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';
import 'package:tastetogether/services/api/api_exception.dart';

/// Notifications ke API calls: list, read, read-all, prefs.
class NotificationService {
  Map<String, dynamic> asMap(dynamic json) {
    if (json is Map) return json.cast<String, dynamic>();
    throw ApiException('Server ka jawab samajh nahi aaya. Dobara try karein.');
  }

  /// GET /api/notifications  ->  { notifications: [...] } (ya items / seedha list)
  Future<List<AppNotification>> getNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    final json = await ApiClient.get(
      ApiEndpoints.notifications,
      query: {'page': '$page', 'limit': '$limit'},
    );
    final raw = json is List
        ? json
        : (json is Map ? (json['notifications'] ?? json['items']) : null);
    return (raw as List? ?? const [])
        .map((e) => AppNotification.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  /// POST /api/notifications/{id}/read
  Future<void> markRead(String id) async {
    await ApiClient.post(ApiEndpoints.notificationRead(id));
  }

  /// POST /api/notifications/read-all
  Future<void> markAllRead() async {
    await ApiClient.post(ApiEndpoints.notificationsReadAll);
  }

  /// GET /api/notifications/prefs
  Future<NotificationPrefs> getPrefs() async {
    final json = asMap(await ApiClient.get(ApiEndpoints.notificationPrefs));
    return NotificationPrefs.fromJson(json);
  }

  /// PATCH /api/notifications/prefs  -> sirf bheje hue switches badalte hain.
  /// Misal: {'pushPrefs': {...}} ya {'emailPrefs': {...}}
  Future<void> updatePrefs(Map<String, dynamic> changes) async {
    await ApiClient.patch(ApiEndpoints.notificationPrefs, body: changes);
  }
}
