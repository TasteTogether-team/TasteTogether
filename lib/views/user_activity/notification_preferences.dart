// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
import 'package:tastetogether/widgets/common/preference_tile.dart';
import 'package:tastetogether/widgets/components/app_card.dart';
import 'package:tastetogether/widgets/components/app_page_layout.dart';
import 'package:tastetogether/widgets/components/section_label.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Notification preferences (Settings se khulti hai).
///
/// 6 switches ki value API se aati hai (GET /api/notifications/prefs) aur
/// badalne par PATCH hoti hai. Jab tak API se value na aaye koi switch
/// (default / dummy value ke saath) nahi dikhta.
class NotificationPreferencesScreen extends StatelessWidget {
  NotificationPreferencesScreen({super.key});

  late final NotificationsViewModel controller = _initController();

  NotificationsViewModel _initController() {
    final vm = Get.isRegistered<NotificationsViewModel>()
        ? Get.find<NotificationsViewModel>()
        : Get.put(NotificationsViewModel());
    // build ke dauran state change na ho, isliye microtask mein load
    Future.microtask(vm.fetchNotificationPreferences);
    return vm;
  }

  Widget divider() =>  Divider(height: 1, color: AppColors.border);

  /// Ek switch badla: PATCH poora body bhejta hai (push ki 4 keys + email ki 2,
  /// jaisa API doc mein hai), sirf badli hui key naye value ke saath. Fail ho to
  /// message, switch wahi rehta hai (kyunke value API ke jawab se aati hai).
  Future<void> _change(String group, String key, bool value) async {
    if (controller.isUpdatingPreferences.value) return;
    final prefs = controller.notificationPreferences.value;
    if (prefs == null) return;

    final push = <String, bool>{
      'likes': prefs.push.likes,
      'comments': prefs.push.comments,
      'follows': prefs.push.follows,
      'saves': prefs.push.saves,
    };
    final email = <String, bool>{
      'digest': prefs.email.digest,
      'tips': prefs.email.tips,
    };
    (group == 'push' ? push : email)[key] = value;

    final ok = await controller.updateNotificationPreferences(
      body: {'push': push, 'email': email},
    );
    if (!ok) {
      AppSnack.error(
        controller.errorMessage.value.isEmpty
            ? l10n.couldNotSavePreferences
            : controller.errorMessage.value,
        title: l10n.oops,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: l10n.notificationPreferences,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Text(
            l10n.chooseWhatToHear,
            style: appFont(
              fontSize: 15.sp,
              height: 22 / 15,
              color: AppColors.textMuted,
            ),
          ),
        ),

        Obx(() {
          final prefs = controller.notificationPreferences.value;

          // API se aane tak spinner, fail ho to message + Try again
          if (prefs == null) {
            if (controller.isLoadingPreferences.value) {
              return Padding(
                padding: EdgeInsets.only(top: 48.h),
                child:  Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.only(top: 48.h),
              child: Column(
                children: [
                  Text(
                    controller.errorMessage.value.isEmpty
                        ? l10n.couldNotLoadPreferences
                        : controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.fetchNotificationPreferences,
                    child: Text(l10n.tryAgain),
                  ),
                ],
              ),
            );
          }

          final push = prefs.push;
          final email = prefs.email;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 20.h),
                child: SectionLabel(l10n.pushNotifications),
              ),
              AppCard(
                child: Column(
                  children: [
                    PreferenceTile(
                      title: l10n.likes,
                      description: l10n.whenLike,
                      value: push.likes,
                      onChanged: (v) => _change('push', 'likes', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: l10n.comments,
                      description: l10n.whenComment,
                      value: push.comments,
                      onChanged: (v) => _change('push', 'comments', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: l10n.newFollowers,
                      description: l10n.whenFollow,
                      value: push.follows,
                      onChanged: (v) => _change('push', 'follows', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: l10n.saves,
                      description: l10n.whenSave,
                      value: push.saves,
                      onChanged: (v) => _change('push', 'saves', v),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.only(top: 16.h),
                child: SectionLabel(l10n.email),
              ),
              AppCard(
                child: Column(
                  children: [
                    PreferenceTile(
                      title: l10n.weeklyDigest,
                      description: l10n.topReviewsFromFollowed,
                      value: email.digest,
                      onChanged: (v) => _change('email', 'digest', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: l10n.tipsAndUpdates,
                      description: l10n.newsAboutFeatures,
                      value: email.tips,
                      onChanged: (v) => _change('email', 'tips', v),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
