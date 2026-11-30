// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_bottomnavbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/saved_viewmodel.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/user_activity/followers.dart';
import 'package:tastetogether/views/user_activity/settings_screen.dart';
import 'package:tastetogether/views/user_activity/edit_profile_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/widgets/common/nav_card.dart';
import 'package:tastetogether/widgets/common/outlined_wide_button.dart';
import 'package:tastetogether/widgets/profile/profile_summary.dart';
import 'package:tastetogether/widgets/profile/reviews_section.dart';

class Profile extends StatelessWidget {
  Profile({super.key});

  late final UserViewModel controller = createController();

  UserViewModel createController() {
    final userViewModel = Get.put(UserViewModel());

    Future.microtask(() async {
      await userViewModel.loadProfile();
      final id = userViewModel.currentUser.value?.id ?? '';
      if (id.isNotEmpty) await userViewModel.loadUserReviews(otherUserId: id);
    });
    return userViewModel;
  }

  Widget buildStatusView() {
    final error = controller.errorMessage.value;
    final failed = error.isNotEmpty && !controller.isProfileLoading.value;
    return Center(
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
                    onPressed: () async {
                      await controller.loadProfile();
                      final id = controller.currentUser.value?.id ?? '';
                      if (id.isNotEmpty) {
                        await controller.loadUserReviews(otherUserId: id);
                      }
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            )
          : const CircularProgressIndicator(color: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = controller.currentUser.value;

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(

          actions: [
            IconButton(
              tooltip: 'Settings',
              onPressed: () => Get.to(() => SettingsScreen()),
              icon: Icon(Icons.settings_outlined, size: 24.r),
            ),
          ],
        ),
        body: profile == null
            ? buildStatusView()
            : NotificationListener<ScrollNotification>(

                onNotification: (n) {
                  if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                    controller.loadMoreUserReviews(profile.id);
                  }
                  return false;
                },
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    await controller.loadProfile();
                    final id = controller.currentUser.value?.id ?? '';
                    if (id.isNotEmpty)
                      await controller.loadUserReviews(otherUserId: id);
                  },
                  child: SingleChildScrollView(

                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                          child: Column(
                            spacing: 12.h,
                            children: [
                              ProfileSummary(
                                profile: profile,
                                bioWithLabel: true,
                                onFollowersTap: () => Get.to(
                                  () => Followers(
                                    userId: profile.id,
                                    initialTab: 0,
                                  ),
                                ),
                                onFollowingTap: () => Get.to(
                                  () => Followers(
                                    userId: profile.id,
                                    initialTab: 1,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                  top: 4.h,
                                ),
                                child: OutlinedWideButton(
                                  label: 'Edit Profile',
                                  onPressed: () =>
                                      Get.to(() => EditProfileScreen()),
                                ),
                              ),
                              Obx(
                                () => NavCard(
                                  icon: Icons.bookmark_border_rounded,
                                  title: 'Saved places',
                                  subtitle:
                                      '${Get.find<SavedViewModel>().places.length} restaurants and dishes',

                                  onTap: () => Get.find<BottomNavbarViewModel>()
                                      .changeIndex(3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: ReviewsSection(
                            label: 'My reviews',
                            reviews: controller.userReviews.toList(),
                            onTap: (review) => Get.to(
                              () => review.dishId != null
                                  ? DishDetails(dishId: review.dishId!)
                                  : ResturantDetails(
                                      restaurantId: review.restaurantId,
                                    ),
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
}
