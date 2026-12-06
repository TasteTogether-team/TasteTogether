// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_bottomnavbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:tastetogether/views/user_activity/followers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/action_sheet.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/confirm_sheet.dart';
import 'package:tastetogether/widgets/profile/follow_button.dart';
import 'package:tastetogether/widgets/profile/profile_summary.dart';
import 'package:tastetogether/widgets/profile/reviews_section.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Screen 17 · Other User's Profile
class PublicProfile extends StatelessWidget {
  PublicProfile({super.key, required this.userId});

  final String userId;

  // har user ka apna controller: Followers screen bhi yehi use karti hai
  late final UserViewModel controller = _initController();

  UserViewModel _initController() {
    final vm = Get.put(UserViewModel(), tag: userId);
    // pichle user ka data na dikhe
    vm.clearViewedUser();
    // build ke dauran state change na ho, isliye microtask mein load
    Future.microtask(() {
      vm.loadUserById(userId);
      vm.loadUserReviews(otherUserId: userId);
    });
    return vm;
  }

  /// Profile aane tak (ya error par) dikhne wali screen
  Widget _statusView() {
    final error = controller.errorMessage.value;
    final failed = error.isNotEmpty && !controller.isViewedUserLoading.value;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton()),
      body: Center(
        child: failed
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        controller.loadUserById(userId);
                        controller.loadUserReviews(otherUserId: userId);
                      },
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              )
            : CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = controller.viewedUser.value;
      if (profile == null || profile.id != userId) return _statusView();

      // Apni hi profile (jaise Followers list se) ho to Follow / options nahi
      final myId = Get.isRegistered<UserViewModel>()
          ? Get.find<UserViewModel>().currentUser.value?.id
          : null;
      final isSelf = myId != null && myId == userId;

      return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          profile.username,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(-0.2),
          ),
        ),
        actions: [
          if (!isSelf)
            IconButton(
              tooltip: l10n.moreOptions,
              onPressed: () => _openOptions(profile.username),
              icon: Icon(Icons.more_horiz_rounded, size: 22.r),
            ),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        // reviews grid ke end par agla page
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
            controller.loadMoreUserReviews(userId);
          }
          return false;
        },
        child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => Future.wait([
          controller.loadUserById(userId),
          controller.loadUserReviews(otherUserId: userId),
        ]),
        child: SingleChildScrollView(
        // list chhoti ho tab bhi pull-to-refresh chale
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Column(
                spacing: 16.h,
                children: [
                  ProfileSummary(
                    profile: profile,
                    followerCount: controller.followerCountOf(
                      userId,
                      fallback: profile.followerCount,
                    ),
                    avatarStyle: 2,
                    onFollowersTap: () => Get.to(
                      () => Followers(userId: userId, initialTab: 0),
                    ),
                    onFollowingTap: () => Get.to(
                      () => Followers(userId: userId, initialTab: 1),
                    ),
                  ),
                  if (!isSelf)
                    FollowButton(
                      isFollowing: controller.isFollowingUser(
                        userId,
                        fallback: profile.isFollowing,
                      ),
                      onPressed: () => controller.toggleFollow(
                        userId,
                        fallback: profile.isFollowing,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 12.h),
              child: ReviewsSection(
                label: l10n.reviews,
                reviews: controller.userReviews.toList(),
                onTap: (review) => Get.to(
                  () => review.dishId != null
                      ? DishDetails(dishId: review.dishId!)
                      : ResturantDetails(restaurantId: review.restaurantId),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
      ),
    );
    });
  }

  /// Profile options (design: Share, Copy link, Mute, Block, Report)
  void _openOptions(String username) {
    ActionSheet.show([
      SheetAction(
        icon: Icons.ios_share_rounded,
        label: l10n.shareProfile,
        // TODO: share sheet (share_plus) + asli deep link jab backend ready ho
        onTap: () {},
      ),
      SheetAction(
        icon: Icons.link_rounded,
        label: l10n.copyProfileLink,
        onTap: () {
          // TODO: asli deep link jab backend ready ho
          Clipboard.setData(
            ClipboardData(text: 'https://tastetogether.app/u/$username'),
          );
          AppSnack.info(
            l10n.profileLinkCopied,
            title: l10n.linkCopied,
            position: SnackPosition.TOP,
          );
        },
      ),
      SheetAction(
        icon: Icons.volume_off_outlined,
        label: l10n.muteUser(username),
        onTap: () => ConfirmSheet.show(
          title: l10n.muteUserQuestion(username),
          message:
              l10n.muteBody,
          confirmLabel: l10n.mute,
          // TODO: API - mute user. Phir Home / Community feed se unki posts hatana.
          // Design: Mute ke baad isi profile par wapas.
          onConfirm: () {},
        ),
      ),
      SheetAction(
        icon: Icons.block_rounded,
        label: l10n.blockUser(username),
        destructive: true,
        onTap: () => ConfirmSheet.show(
          title: l10n.blockUserQuestion(username),
          message:
              l10n.blockBody,
          confirmLabel: l10n.block,
          // TODO: API - block user
          onConfirm: () {
            // Design: Block ke baad Home Feed par
            Get.until((route) => route.isFirst);
            Get.find<BottomNavbarViewModel>().changeIndex(0);
          },
        ),
      ),
      SheetAction(
        icon: Icons.flag_outlined,
        label: l10n.reportUser,
        destructive: true,
        // TODO: API - report user (design mein iska alag screen nahi)
        onTap: () {},
      ),
    ]);
  }
}
