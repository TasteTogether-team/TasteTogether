// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_ui_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';

class SettingsController extends GetxController {
  static const String appVersion = 'v1.0.0';

  final AuthController auth = Get.find<AuthController>();

  final UserViewModel user = Get.put(UserViewModel());

  final userName = ''.obs;
  final userEmail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fillFrom(user.currentUser.value);

    ever(user.currentUser, fillFrom);
    if (user.currentUser.value == null) user.loadProfile();
  }

  void fillFrom(UserModel? u) {
    userName.value = u?.fullName ?? '';
    userEmail.value = u?.email ?? '';
  }

  Future<void> logout() async {
    user.clearProfile();
    user.clearUserReviews();

    if (Get.isRegistered<NotificationsViewModel>()) {
      Get.find<NotificationsViewModel>().clearAll();
    }
    SavedStateStore.to.clear();
    await auth.logout();
  }
}
