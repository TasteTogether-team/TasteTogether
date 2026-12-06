// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/utils/helpers.dart';

import 'package:tastetogether/viewmodels/user_activity/followers.dart';
import 'package:tastetogether/views/user_activity/public_profile.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/empty_state.dart';
import 'package:tastetogether/widgets/explore/custom_searchfield.dart';
import 'package:tastetogether/widgets/home_feed/tabbar.dart';
import 'package:tastetogether/widgets/profile/person_tile.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Screen 18 · Followers / Following (profile ke stats par tap se khulti hai)
class Followers extends StatelessWidget {
  Followers({super.key, required this.userId, this.initialTab = 0});

  final String userId;
  final int initialTab;

  late final FollowersViewModel controller = Get.put(
    FollowersViewModel(userId: userId, initialTab: initialTab),
    tag: userId,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        leading: const AppBackButton(),
        title: Obx(
          () => Text(
            controller.user.viewedUser.value?.username ?? '',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: tracking(-0.2),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // 2 barabar tabs (design: flex 1 + flex 1)
          Obx(() {
            final user = controller.user.viewedUser.value;
            final followerCount = controller.user.followerCountOf(
              userId,
              fallback: user?.followerCount ?? 0,
            );
            return AppTabBar(
              isScrollable: false,
              controller: controller.tabController,
              tabs: [
                l10n.followersCount(followerCount, compactCount(followerCount)),
                l10n.followingCountLabel(compactCount(user?.followingCount ?? 0)),
              ],
            );
          }),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
            child: Obx(
              () => SearchTextField(
                hintText: controller.currentTab.value == 0
                    ? l10n.searchFollowers
                    : l10n.searchFollowing,
                controller: controller.searchController,
                onChanged: controller.search,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.r,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final list = controller.visible;
              if (list.isEmpty && controller.isListLoading) {
                return  Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              final error = controller.user.errorMessage.value;
              if (list.isEmpty && error.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: controller.reload,
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                );
              }
              if (list.isEmpty) {
                return SingleChildScrollView(
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: l10n.noResults,
                    message: l10n.tryDifferentName,
                    actionLabel: l10n.clearSearch,
                    onAction: controller.clearSearch,
                  ),
                );
              }
              return NotificationListener<ScrollNotification>(
                // list ke end par agla page
                onNotification: (n) {
                  if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                    controller.loadMore();
                  }
                  return false;
                },
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) => PersonTile(
                    person: list[i],
                    isFollowing: controller.isFollowing(list[i]),
                    onTap: () =>
                        Get.to(() => PublicProfile(userId: list[i].id)),
                    onToggleFollow: () => controller.toggleFollow(list[i]),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
