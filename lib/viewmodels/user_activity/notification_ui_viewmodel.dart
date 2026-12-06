
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_ui_model.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';

/// UI ke liye helpers. API wala NotificationsViewModel waisa hi hai,
/// ye extension uske upar sirf screens ki zarurat ki cheezein deta hai.
extension NotificationsViewModelUi on NotificationsViewModel {
  /// Home ke bell ke liye (Obx ke andar parho, to reactive hai)
  bool get hasUnread =>
      newNotifications.any((n) => !n.read) ||
      earlierNotifications.any((n) => !n.read);

  /// "New" section
  List<AppNotification> get newItems => newNotifications
      .map((n) => AppNotification.fromApi(n, review: reviews[n.targetId]))
      .toList();

  /// "Earlier" section
  List<AppNotification> get earlierItems => earlierNotifications
      .map((n) => AppNotification.fromApi(n, review: reviews[n.targetId]))
      .toList();

  /// Logout par (agla user purani notifications na dekhe)
  void clearAll() {
    newNotifications.clear();
    earlierNotifications.clear();
    reviews.clear();
    notificationPreferences.value = null;
    errorMessage.value = '';
  }
}
