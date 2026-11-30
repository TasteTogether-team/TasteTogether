// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
import 'package:tastetogether/widgets/common/preference_tile.dart';
import 'package:tastetogether/widgets/components/app_card.dart';
import 'package:tastetogether/widgets/components/app_page_layout.dart';
import 'package:tastetogether/widgets/components/section_label.dart';

class NotificationPreferencesScreen extends StatelessWidget {
  NotificationPreferencesScreen({super.key});

  late final NotificationsViewModel controller = createController();

  NotificationsViewModel createController() {
    final notificationsViewModel = Get.isRegistered<NotificationsViewModel>()
        ? Get.find<NotificationsViewModel>()
        : Get.put(NotificationsViewModel());

    Future.microtask(notificationsViewModel.fetchNotificationPreferences);
    return notificationsViewModel;
  }

  Widget divider() => const Divider(height: 1, color: AppColors.border);

  Future<void> changePreference(String group, String key, bool value) async {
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
      Get.snackbar(
        'Oops',
        controller.preferencesError.value.isEmpty
            ? 'Could not save your preferences.'
            : controller.preferencesError.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      title: 'Notification preferences',
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Text(
            'Choose what you want to hear about. You can change this any time.',
            style: GoogleFonts.dmSans(
              fontSize: 15.sp,
              height: 22 / 15,
              color: AppColors.textMuted,
            ),
          ),
        ),

        Obx(() {
          final prefs = controller.notificationPreferences.value;

          if (prefs == null) {
            if (controller.isLoadingPreferences.value) {
              return Padding(
                padding: EdgeInsets.only(top: 48.h),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.only(top: 48.h),
              child: Column(
                children: [
                  Text(
                    controller.preferencesError.value.isEmpty
                        ? 'Could not load your preferences.'
                        : controller.preferencesError.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                  TextButton(
                    onPressed: controller.fetchNotificationPreferences,
                    child: const Text('Try again'),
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
                child: const SectionLabel('Push notifications'),
              ),
              AppCard(
                child: Column(
                  children: [
                    PreferenceTile(
                      title: 'Likes',
                      description: 'When someone likes your review',
                      value: push.likes,
                      onChanged: (v) => changePreference('push', 'likes', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: 'Comments',
                      description: 'When someone comments on your review',
                      value: push.comments,
                      onChanged: (v) => changePreference('push', 'comments', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: 'New followers',
                      description: 'When someone starts following you',
                      value: push.follows,
                      onChanged: (v) => changePreference('push', 'follows', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: 'Saves',
                      description: 'When someone saves your review',
                      value: push.saves,
                      onChanged: (v) => changePreference('push', 'saves', v),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.only(top: 16.h),
                child: const SectionLabel('Email'),
              ),
              AppCard(
                child: Column(
                  children: [
                    PreferenceTile(
                      title: 'Weekly digest',
                      description: 'Top reviews from people you follow',
                      value: email.digest,
                      onChanged: (v) => changePreference('email', 'digest', v),
                    ),
                    divider(),
                    PreferenceTile(
                      title: 'Tips and updates',
                      description: 'News about new features',
                      value: email.tips,
                      onChanged: (v) => changePreference('email', 'tips', v),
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
