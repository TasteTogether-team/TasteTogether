// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_bottomnavbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_tabbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_ui_viewmodel.dart';
//import 'package:tastetogether/viewmodels/main_application/main_application_models_home_feed_viewmodel_bottomnavbar_view_model.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
//import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel_ext.dart';

import 'package:tastetogether/views/main_application/create_review.dart';
import 'package:tastetogether/views/user_activity/notifications.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
//import 'package:tastetogether/viewmodels/user_activity_models/notifications_viewmodel/notifications_view_model.dart';
import 'package:tastetogether/widgets/common/chip_row.dart';
import 'package:tastetogether/widgets/common/empty_state.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/app_assets.dart';
//import 'package:tastetogether/viewmodels/main_application_models/home_feed_viewmodel/tabbar_view_model.dart';
import 'package:tastetogether/widgets/home_feed/feed_list.dart';
import 'package:tastetogether/widgets/home_feed/tabbar.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class HomeFeed extends StatelessWidget {
  HomeFeed({super.key});

  final TabbarViewModel tabbarcontroller = Get.put(TabbarViewModel());

  late final NotificationsViewModel notificationsController =
      initNotifications();

  NotificationsViewModel initNotifications() {
    final notificationsViewModel = Get.put(NotificationsViewModel());

    notificationsViewModel.fetchNotifications();

    return notificationsViewModel;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // #F8F7F4
      body: SafeArea(
        child: Column(
          children: [
            //////// header (design: 56 high) ////////
            Container(
              height: 56.h,
              padding: EdgeInsetsDirectional.only(start: 16.w, end: 8.w),
              child: Row(
                children: [
                  ///// logo and title /////
                  Expanded(
                    child: Row(
                      spacing: 8.w,
                      children: [
                        Image.asset(AppAssets.logo, width: 30.r, height: 30.r),
                        // choti screen / bara font par text kat jaye, Row na phate
                        Flexible(
                          child: Text(
                            'TasteTogether',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: tracking(-0.4),
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  ///// search icon (44 box) /////
                  IconButton(
                    // Design: Search icon -> Explore (bottom navbar ka 2nd tab)
                    onPressed: () =>
                        Get.find<BottomNavbarViewModel>().changeIndex(1),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 44.r,
                      height: 44.r,
                    ),
                    icon: ImageIcon(
                      const AssetImage(AppAssets.search),
                      size: 44.r,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  ///// bell icon: 24 logical, 44 touch target /////
                  // Unread ho to bellUnread asset, warna bell asset.
                  // Dot code se nahi bana, sirf asset se aata hai.
                  ///// bell icon: 24 logical, 44 touch target /////
                  // Dot code se banta hai: unread ho to hi dikhta hai
                  IconButton(
                    onPressed: () => Get.to(() => Notifications()),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 44.r,
                      height: 44.r,
                    ),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          AppAssets.bell,
                          width: 24.r,
                          height: 24.r,
                          color: AppColors.textPrimary,
                        ),
                        PositionedDirectional(
                          end: 0,
                          top: 0,
                          child: Obx(
                            () => notificationsController.hasUnread
                                ? Container(
                                    width: 10.r,
                                    height: 10.r,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.background,
                                        width: 1.5,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            //////// TabBar (Following | Community) ////////
            AppTabBar(
              tabs: [l10n.following, l10n.community],
              controller: tabbarcontroller.tabController,
            ),

            Expanded(
              child: TabBarView(
                controller: tabbarcontroller.tabController,
                children: [
                  // Following: jin ko follow karte ho unki posts
                  FeedList(
                    posts: tabbarcontroller.followingPosts,
                    onLike: tabbarcontroller.toggleLike,
                    onSave: tabbarcontroller.toggleSave,
                    onRefresh: tabbarcontroller.refreshFeeds,
                    isLoading: tabbarcontroller.isLoading,
                    onLoadMore: () => tabbarcontroller.loadMore(0),
                    isLoadingMore: tabbarcontroller.isLoadingMore,
                    emptyState: EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: l10n.noPostsYet,
                      message: l10n.followFoodLovers,
                      actionLabel: l10n.findPeople,
                      onAction: () => tabbarcontroller.goToTab(1),
                    ),
                  ),

                  // Community: sab ki posts + Trending / New chips
                  Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 12.h),
                        child: Obx(
                          () => ChipRow(
                            labels: TabbarViewModel.communityFilters,
                            selectedIndex:
                                tabbarcontroller.communityFilter.value,
                            onSelected: tabbarcontroller.selectCommunityFilter,
                          ),
                        ),
                      ),
                      Expanded(
                        child: FeedList(
                          posts: tabbarcontroller.communityPosts,
                          onLike: tabbarcontroller.toggleLike,
                          onSave: tabbarcontroller.toggleSave,
                          onRefresh: tabbarcontroller.refreshFeeds,
                          isLoading: tabbarcontroller.isLoading,
                          onLoadMore: () => tabbarcontroller.loadMore(1),
                          isLoadingMore: tabbarcontroller.isLoadingMore,
                          emptyState: EmptyState(
                            icon: Icons.restaurant_menu_rounded,
                            title: l10n.nothingHereYet,
                            message: l10n.beFirstToReview,
                            actionLabel: l10n.writeReviewShort,
                            onAction: () async {
                              final created = await Get.to(
                                () => CreateReview(),
                              );
                              // review publish hua: feed dobara load
                              if (created != null) {
                                tabbarcontroller.refreshFeeds();
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
