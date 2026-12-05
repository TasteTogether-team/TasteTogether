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
                      child: const Text('Try again'),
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
            letterSpacing: -0.2,
          ),
        ),
        actions: [
          if (!isSelf)
            IconButton(
              tooltip: 'More options',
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
                label: 'Reviews',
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
        label: 'Share profile',
        // TODO: share sheet (share_plus) + asli deep link jab backend ready ho
        onTap: () {},
      ),
      SheetAction(
        icon: Icons.link_rounded,
        label: 'Copy profile link',
        onTap: () {
          // TODO: asli deep link jab backend ready ho
          Clipboard.setData(
            ClipboardData(text: 'https://tastetogether.app/u/$username'),
          );
          AppSnack.info(
            'Profile link copied.',
            title: 'Link copied',
            position: SnackPosition.TOP,
          );
        },
      ),
      SheetAction(
        icon: Icons.volume_off_outlined,
        label: 'Mute $username',
        onTap: () => ConfirmSheet.show(
          title: 'Mute $username?',
          message:
              'Their reviews won’t show in your Home or Community feed. You will still follow each other, and they are not told.',
          confirmLabel: 'Mute',
          // TODO: API - mute user. Phir Home / Community feed se unki posts hatana.
          // Design: Mute ke baad isi profile par wapas.
          onConfirm: () {},
        ),
      ),
      SheetAction(
        icon: Icons.block_rounded,
        label: 'Block $username',
        destructive: true,
        onTap: () => ConfirmSheet.show(
          title: 'Block $username?',
          message:
              'They won’t be able to see your profile or reviews, and you won’t see theirs. They are not told that you blocked them.',
          confirmLabel: 'Block',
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
        label: 'Report user',
        destructive: true,
        // TODO: API - report user (design mein iska alag screen nahi)
        onTap: () {},
      ),
    ]);
  }
}
