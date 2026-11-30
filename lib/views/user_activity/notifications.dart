// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/models/main_application/post_models.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_ui_model.dart';

import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_bottomnavbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_ui_viewmodel.dart';

import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';

import 'package:tastetogether/views/main_application/comments.dart';
import 'package:tastetogether/views/user_activity/public_profile.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/empty_state.dart';
import 'package:tastetogether/widgets/notifications/notification_tile.dart';

class Notifications extends StatelessWidget {
  Notifications({super.key});

  late final NotificationsViewModel controller = createController();

  NotificationsViewModel createController() {
    final notificationsViewModel = Get.isRegistered<NotificationsViewModel>()
        ? Get.find<NotificationsViewModel>()
        : Get.put(NotificationsViewModel());

    Future.microtask(notificationsViewModel.fetchNotifications);
    return notificationsViewModel;
  }

  final ReviewService reviewService = ReviewService();

  final RxBool isOpening = false.obs;

  Future<void> openNotification(AppNotification n) async {
    if (n.isUnread) controller.markNotificationAsRead(n.id);

    if (!n.isAboutReview) {
      if (n.actorId.isNotEmpty) Get.to(() => PublicProfile(userId: n.actorId));
      return;
    }
    if (isOpening.value) return;
    isOpening.value = true;
    try {
      final review = await reviewService.getReview(n.targetId);
      Get.to(() => Comments(post: Post.fromReview(review)));
    } catch (e) {
      Get.snackbar(
        'Error',
        e is ApiException ? e.message : 'Could not open this review.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isOpening.value = false;
    }
  }

  static const thumbColors = [
    AppColors.photoPlaceholder2,
    AppColors.fieldBorder,
    AppColors.photoPlaceholder3,
    AppColors.photoPlaceholder1,
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(

      onPopInvokedWithResult: (didPop, _) {
        if (didPop && controller.hasUnread) {
          controller.markAllNotificationsAsRead();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          centerTitle: false,
          leading: const AppBackButton(),
          title: Text(
            'Notifications',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        body: Obx(() {
          final unread = controller.newItems;
          final earlier = controller.earlierItems;

          if (unread.isEmpty && earlier.isEmpty) {
            if (controller.isLoadingNotifications.value) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        controller.errorMessage.value,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: controller.fetchNotifications,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.fetchNotifications,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications yet',
                  message:
                      'When people like, comment on or follow you, it will show up here.',
                  actionLabel: 'Explore restaurants',
                  onAction: () {
                    Get.back();
                    Get.find<BottomNavbarViewModel>().changeIndex(1);
                  },
                ),
              ),
            );
          }

          Widget tile(int i, List<AppNotification> items) => NotificationTile(
            notification: items[i],
            thumbnailColor: thumbColors[i % thumbColors.length],
            onTap: () => openNotification(items[i]),
          );

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.fetchNotifications,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (unread.isNotEmpty) ...[
                  const NotificationSectionLabel('New'),
                  for (var i = 0; i < unread.length; i++) tile(i, unread),
                ],
                if (earlier.isNotEmpty) ...[
                  NotificationSectionLabel('Earlier', topGap: unread.isNotEmpty),
                  for (var i = 0; i < earlier.length; i++) tile(i, earlier),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }
}

class NotificationSectionLabel extends StatelessWidget {
  const NotificationSectionLabel(this.label, {super.key, this.topGap = false});

  final String label;
  final bool topGap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topGap ? 8.h : 0),
      child: Container(
        constraints: BoxConstraints(minHeight: 36.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        alignment: Alignment.centerLeft,
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.52,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
