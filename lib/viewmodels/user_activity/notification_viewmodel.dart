
import 'package:get/get.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_pref_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_read_model.dart';
import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/services/api_services/notification_service.dart';
import 'package:tastetogether/services/fcm/fcm_service.dart';
import 'package:tastetogether/services/api_services/review_service.dart';

class NotificationsViewModel extends GetxController {
  final NotificationsService notificationsService =
      NotificationsService();

  // Notifications Lists
  final RxList<NotificationModel> newNotifications =
      <NotificationModel>[].obs;

  final RxList<NotificationModel> earlierNotifications =
      <NotificationModel>[].obs;

  // Review details (dish name, photo) for like / comment / save notifications,
  // fetched with GET /api/reviews/{targetId}. Key = review id.
  final RxMap<String, ReviewModel> reviews = <String, ReviewModel>{}.obs;
  final ReviewService _reviewService = ReviewService();

  // Notification Preferences
  final Rxn<NotificationPreferencesModel> notificationPreferences =
      Rxn<NotificationPreferencesModel>();

  // Loading States
  final RxBool isLoadingNotifications = false.obs;
  final RxBool isMarkingNotificationRead = false.obs;
  final RxBool isMarkingAllRead = false.obs;
  final RxBool isLoadingPreferences = false.obs;
  final RxBool isUpdatingPreferences = false.obs;

  // Error State
  final RxString errorMessage = ''.obs;

  // GET Notifications
  Future<void> fetchNotifications() async {
    try {
      isLoadingNotifications.value = true;
      errorMessage.value = '';

      final response =
          await notificationsService.getNotifications();

      newNotifications.assignAll(response.newNotifications);
      earlierNotifications.assignAll(response.earlier);
      loadReviews(); // list pehle dikh jati hai, review details baad mein aati hain
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoadingNotifications.value = false;
    }
  }

  // Review details for notifications that are about a review (not follows).
  // A failed or deleted review is skipped; that row keeps the plain text and placeholder.
  Future<void> loadReviews() async {
    final ids = <String>{
      for (final n in [...newNotifications, ...earlierNotifications])
        if (n.targetType.toLowerCase() == 'review' &&
            n.targetId.isNotEmpty &&
            !n.type.toLowerCase().contains('follow') &&
            !reviews.containsKey(n.targetId))
          n.targetId,
    };
    await Future.wait(
      ids.map((id) async {
        try {
          reviews[id] = await _reviewService.getReview(id);
        } catch (_) {}
      }),
    );
  }

  // POST Mark One Notification as Read
  Future<NotificationReadModel?> markNotificationAsRead(
    String notificationId,
  ) async {
    try {
      isMarkingNotificationRead.value = true;
      errorMessage.value = '';

      final response =
          await notificationsService.markNotificationAsRead(
        notificationId,
      );

      if (response.read) {
        await fetchNotifications();
      }

      return response;
    } catch (e) {
      errorMessage.value = e.toString();
      return null;
    } finally {
      isMarkingNotificationRead.value = false;
    }
  }

  // POST Mark All Notifications as Read
  Future<bool> markAllNotificationsAsRead() async {
    try {
      isMarkingAllRead.value = true;
      errorMessage.value = '';

      await notificationsService.markAllNotificationsAsRead();

      await fetchNotifications();

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isMarkingAllRead.value = false;
    }
  }

  // GET Notification Preferences
  Future<void> fetchNotificationPreferences() async {
    try {
      isLoadingPreferences.value = true;
      errorMessage.value = '';

      final response =
          await notificationsService.getNotificationPreferences();

      notificationPreferences.value = response;
      FcmService.to.savePrefs(response.push);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoadingPreferences.value = false;
    }
  }

  // PATCH Notification Preferences
  Future<bool> updateNotificationPreferences({
    required Map<String, dynamic> body,
  }) async {
    try {
      isUpdatingPreferences.value = true;
      errorMessage.value = '';

      final response =
          await notificationsService.updateNotificationPreferences(
        body: body,
      );

      notificationPreferences.value = response;
      FcmService.to.savePrefs(response.push); // push switches Firestore mein bhi

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isUpdatingPreferences.value = false;
    }
  }
}
