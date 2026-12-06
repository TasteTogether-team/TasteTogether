// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/models/main_application/post_models.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_ui_model.dart';
//import 'package:tastetogether/models/user_activity/notification_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_bottomnavbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_ui_viewmodel.dart';
//import 'package:tastetogether/viewmodels/main_application/main_application_models_home_feed_viewmodel_bottomnavbar_view_model.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
//import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel_ext.dart';
import 'package:tastetogether/views/main_application/comments.dart';
import 'package:tastetogether/views/user_activity/public_profile.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/empty_state.dart';
import 'package:tastetogether/widgets/notifications/notification_tile.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Screen 08 · Notifications (Home ke bell se khulti hai)
class Notifications extends StatelessWidget {
  Notifications({super.key});

  // Home pehle hi isay bana deta hai (bell ka dot), warna yahan bana lo
  late final NotificationsViewModel controller = _initController();

  NotificationsViewModel _initController() {
    final vm = Get.isRegistered<NotificationsViewModel>()
        ? Get.find<NotificationsViewModel>()
        : Get.put(NotificationsViewModel());
    // har dafa kholne par taaza list (build ke dauran state change na ho, isliye microtask)
    Future.microtask(vm.fetchNotifications);
    return vm;
  }

  final ReviewService _reviewService = ReviewService();

  // review kholne ki request chal rahi ho to dobara tap na chale
  final RxBool _opening = false.obs;

  /// Design: Follow row -> us user ki profile, Like / comment row -> Comments
  Future<void> _open(AppNotification n) async {
    if (n.isUnread) controller.markNotificationAsRead(n.id);

    if (!n.isAboutReview) {
      if (n.actorId.isNotEmpty) Get.to(() => PublicProfile(userId: n.actorId));
      return;
    }
    if (_opening.value) return;
    _opening.value = true;
    try {
      final review = await _reviewService.getReview(n.targetId);
      Get.to(() => Comments(post: Post.fromReview(review)));
    } catch (e) {
      AppSnack.error(
        e is ApiException ? e.message : l10n.couldNotOpenReview,
      );
    } finally {
      _opening.value = false;
    }
  }

  static List<Color> get thumbColors => [
    AppColors.photoPlaceholder2, // #DCC5B3
    AppColors.fieldBorder, // #D2B7A3
    AppColors.photoPlaceholder3, // #C9A892
    AppColors.photoPlaceholder1, // #E2CDBD
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // screen band hone par sab "read" ho jati hain (bell ka dot hat jata hai)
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
            l10n.notifications,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: tracking(-0.2),
            ),
          ),
        ),
        body: Obx(() {
          final unread = controller.newItems;
          final earlier = controller.earlierItems;

          if (unread.isEmpty && earlier.isEmpty) {
            // pehli load: spinner
            if (controller.isLoadingNotifications.value) {
              return  Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            // load fail hui: message + Try again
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
                        child: Text(l10n.tryAgain),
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
                  title: l10n.noNotificationsYet,
                  message:
                      l10n.noNotificationsMessage,
                  actionLabel: l10n.exploreRestaurants,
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
            onTap: () => _open(items[i]),
          );

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.fetchNotifications,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (unread.isNotEmpty) ...[
                  NotificationSectionLabel(l10n.newLabel),
                  for (var i = 0; i < unread.length; i++) tile(i, unread),
                ],
                if (earlier.isNotEmpty) ...[
                  NotificationSectionLabel(l10n.earlier, topGap: unread.isNotEmpty),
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
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(0.52), // 0.04em
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}