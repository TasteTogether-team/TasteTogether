
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_ui_model.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';

extension NotificationsViewModelUi on NotificationsViewModel {
  bool get hasUnread =>
      newNotifications.any((n) => !n.read) ||
      earlierNotifications.any((n) => !n.read);

  List<AppNotification> get newItems => newNotifications
      .map((n) => AppNotification.fromApi(n, review: reviews[n.targetId]))
      .toList();

  List<AppNotification> get earlierItems => earlierNotifications
      .map((n) => AppNotification.fromApi(n, review: reviews[n.targetId]))
      .toList();

  void clearAll() {
    newNotifications.clear();
    earlierNotifications.clear();
    reviews.clear();
    notificationPreferences.value = null;
    errorMessage.value = '';
    preferencesError.value = '';
  }
}
