// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/notification_service.dart';
import 'package:tastetogether/viewmodels/auth_controller.dart';

class NotificationPreferencesViewModel extends GetxController {
  final AuthController auth = Get.find<AuthController>();
  final _service = NotificationService();

  final RxBool likes = true.obs;
  final RxBool comments = true.obs;
  final RxBool newFollowers = true.obs; // backend: follows
  final RxBool saves = true.obs;

  final RxBool weeklyDigest = true.obs; // backend: digest
  final RxBool tipsAndUpdates = true.obs; // backend: tips

  @override
  void onInit() {
    super.onInit();
    // Pehle profile se bharo (turant dikhe), phir GET /notifications/prefs se
    fillFrom(auth.currentUser.value?.pushPrefs, auth.currentUser.value?.emailPrefs);
    loadPrefs();
  }

  void fillFrom(PushPrefs? push, EmailPrefs? email) {
    if (push != null) {
      likes.value = push.likes;
      comments.value = push.comments;
      newFollowers.value = push.follows;
      saves.value = push.saves;
    }
    if (email != null) {
      weeklyDigest.value = email.digest;
      tipsAndUpdates.value = email.tips;
    }
  }

  /// GET /api/notifications/prefs
  Future<void> loadPrefs() async {
    try {
      final prefs = await _service.getPrefs();
      fillFrom(prefs.push, prefs.email);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    }
  }

  Map<String, dynamic> get pushBody => {
    'pushPrefs': {
      'likes': likes.value,
      'comments': comments.value,
      'follows': newFollowers.value,
      'saves': saves.value,
    },
  };

  Map<String, dynamic> get emailBody => {
    'emailPrefs': {'digest': weeklyDigest.value, 'tips': tipsAndUpdates.value},
  };

  Future<void> setPush(RxBool setting, bool value) =>
      save(setting, value, () => pushBody);

  Future<void> setEmail(RxBool setting, bool value) =>
      save(setting, value, () => emailBody);

  /// Switch turant badalta hai; server fail kare to wapas purani value.
  /// PATCH /api/notifications/prefs
  Future<void> save(
    RxBool setting,
    bool value,
    Map<String, dynamic> Function() body,
  ) async {
    final old = setting.value;
    setting.value = value;
    try {
      await _service.updatePrefs(body());
      // Profile ki copy bhi sath sath update (dusri screens isi se padhti hain)
      final user = auth.currentUser.value;
      if (user != null) {
        auth.currentUser.value = user.copyWith(
          pushPrefs: PushPrefs(
            likes: likes.value,
            comments: comments.value,
            follows: newFollowers.value,
            saves: saves.value,
          ),
          emailPrefs: EmailPrefs(
            digest: weeklyDigest.value,
            tips: tipsAndUpdates.value,
          ),
        );
      }
    } on ApiException catch (e) {
      setting.value = old;
      _showError(e.message);
    } catch (_) {
      setting.value = old;
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    }
  }

  void _showError(String message) {
    Get.snackbar('Oops', message, snackPosition: SnackPosition.BOTTOM);
  }
}
