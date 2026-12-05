// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/viewmodels/authentication/auth_viewmodel.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_ui_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';

/// ViewModel of the Settings screen.
///
/// GetStorage: Settings design mein koi switch / option nahi jo yaad rakhna ho
/// (har row sirf dusri screen kholti hai), is liye local storage nahi.
class SettingsController extends GetxController {
  // TODO: replace with the real app version (package_info_plus) later.
  static const String appVersion = 'v1.0.0';

  final AuthController auth = Get.find<AuthController>();

  /// Logged in user ka profile (Profile tab wala hi controller)
  final UserViewModel user = Get.put(UserViewModel());

  /// Top card: naam aur email, UserViewModel.currentUser se.
  final userName = ''.obs;
  final userEmail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fillFrom(user.currentUser.value);
    // Edit Profile mein naam badle to yahan bhi turant badal jaye
    ever(user.currentUser, fillFrom);
    if (user.currentUser.value == null) user.loadProfile();
  }

  void fillFrom(UserModel? u) {
    userName.value = u?.fullName ?? '';
    userEmail.value = u?.email ?? '';
  }

  /// Pehle is user ka profile data saaf karta hai (agla login purana na dekhe),
  /// phir token hatana, API logout aur Welcome par jana AuthController karta hai
  Future<void> logout() async {
    user.clearProfile();
    user.clearUserReviews();
    // agla login purani notifications / bell ka dot na dekhe
    if (Get.isRegistered<NotificationsViewModel>()) {
      Get.find<NotificationsViewModel>().clearAll();
    }
    SavedStateStore.to.clear();
    await auth.logout();
  }
}
