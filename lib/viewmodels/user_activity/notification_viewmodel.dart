
import 'package:get/get.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_pref_model.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_read_model.dart';
import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/services/api_services/notification_service.dart';
import 'package:tastetogether/services/FCM/fcm_service.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/review_service.dart';

String readableError(Object error) {
  if (error is ApiException) return error.message;
  return 'Something went wrong. Please try again.';
}

class NotificationsViewModel extends GetxController {
  final NotificationsService notificationsService =
      NotificationsService();

  final RxList<NotificationModel> newNotifications =
      <NotificationModel>[].obs;

  final RxList<NotificationModel> earlierNotifications =
      <NotificationModel>[].obs;

  final RxMap<String, ReviewModel> reviews = <String, ReviewModel>{}.obs;
  final ReviewService reviewService = ReviewService();

  final Rxn<NotificationPreferencesModel> notificationPreferences =
      Rxn<NotificationPreferencesModel>();

  final RxBool isLoadingNotifications = false.obs;
  final RxBool isMarkingNotificationRead = false.obs;
  final RxBool isMarkingAllRead = false.obs;
  final RxBool isLoadingPreferences = false.obs;
  final RxBool isUpdatingPreferences = false.obs;

  final RxString errorMessage = ''.obs;
  final RxString preferencesError = ''.obs;

  Future<void> fetchNotifications() async {
    try {
      isLoadingNotifications.value = true;
      errorMessage.value = '';

      final response =
          await notificationsService.getNotifications();

      newNotifications.assignAll(response.newNotifications);
      earlierNotifications.assignAll(response.earlier);
      loadReviewDetails();
    } catch (e) {
      errorMessage.value = readableError(e);
    } finally {
      isLoadingNotifications.value = false;
    }
  }

  Future<void> loadReviewDetails() async {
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
          reviews[id] = await reviewService.getReview(id);
        } catch (_) {}
      }),
    );
  }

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
      errorMessage.value = readableError(e);
      return null;
    } finally {
      isMarkingNotificationRead.value = false;
    }
  }

  Future<bool> markAllNotificationsAsRead() async {
    try {
      isMarkingAllRead.value = true;
      errorMessage.value = '';

      await notificationsService.markAllNotificationsAsRead();

      await fetchNotifications();

      return true;
    } catch (e) {
      errorMessage.value = readableError(e);
      return false;
    } finally {
      isMarkingAllRead.value = false;
    }
  }

  Future<void> fetchNotificationPreferences() async {
    try {
      isLoadingPreferences.value = true;
      preferencesError.value = '';

      final response =
          await notificationsService.getNotificationPreferences();

      notificationPreferences.value = response;
      FcmService.to.savePrefs(response.push);
    } catch (e) {
      preferencesError.value = readableError(e);
    } finally {
      isLoadingPreferences.value = false;
    }
  }

  Future<bool> updateNotificationPreferences({
    required Map<String, dynamic> body,
  }) async {
    try {
      isUpdatingPreferences.value = true;
      preferencesError.value = '';

      final response =
          await notificationsService.updateNotificationPreferences(
        body: body,
      );

      notificationPreferences.value = response;
      FcmService.to.savePrefs(response.push);

      return true;
    } catch (e) {
      preferencesError.value = readableError(e);
      return false;
    } finally {
      isUpdatingPreferences.value = false;
    }
  }
}
