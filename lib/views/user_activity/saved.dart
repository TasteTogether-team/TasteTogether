// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_bottomnavbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/saved_viewmodel.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/theme/appcolors.dart';

import 'package:tastetogether/widgets/common/chip_row.dart';
import 'package:tastetogether/widgets/common/empty_state.dart';
import 'package:tastetogether/widgets/common/result_tile.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Screen 11 · Saved Places (bottom navbar ka 4th tab)
class Saved extends StatelessWidget {
  Saved({super.key});

  final SavedViewModel controller = Get.put(SavedViewModel());

  static List<Color> get colors => [
    AppColors.photoPlaceholder2, // #DCC5B3
    AppColors.photoPlaceholder3, // #C9A892
    AppColors.fieldBorder, // #D2B7A3
    AppColors.photoPlaceholder1, // #E2CDBD
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 16.w,
        title: Text(
          l10n.savedPlacesTitle,
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(-0.56),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16.w),
            child: Center(
              child: Obx(
                () => Text(
                  l10n.savedCount(lnum(controller.places.length)),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Obx(
              () => ChipRow(
                labels: SavedViewModel.filters,
                selectedIndex: controller.selectedFilter.value,
                onSelected: controller.selectFilter,
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              // sirf wo items jinka restaurant/dish data API se aaya ho
              final list = controller.visible
                  .where((item) => item.restaurant != null || item.dish != null)
                  .toList();
              if (list.isEmpty && controller.isLoading.value) {
                return  Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (list.isEmpty) {
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.fetchSaved,
                  child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: l10n.nothingSavedYet,
                    message: l10n.tapBookmark,
                    actionLabel: l10n.exploreRestaurants,
                    // Explore bottom navbar ka 2nd tab hai
                    onAction: () =>
                        Get.find<BottomNavbarViewModel>().changeIndex(1),
                  ),
                  ),
                );
              }
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.fetchSaved,
                // list ke end ke qareeb pahunchne par agla page load hota hai
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                      controller.loadMoreSaved();
                    }
                    return false;
                  },
                  child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                // har card ke neeche 12 (Padding), isliye last par 16 - 12 = 4
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
                itemCount: list.length + (controller.isLoadingMore.value ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == list.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child:  Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }
                  final place = list[i];
                  final dish = place.dish;
                  final restaurant = place.restaurant;
                  final isDish = place.type == 'dish' && dish != null;
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: ResultTile(
                      name: isDish ? dish.name : restaurant!.name,
                      subtitle: isDish
                          ? l10n.dishWithRestaurant(dish.restaurantName)
                          : (restaurant!.neighborhood.isEmpty
                              ? l10n.restaurant
                              : l10n.restaurantWithNeighborhood(restaurant.neighborhood)),
                      rating: isDish ? dish.avgRating : restaurant!.avgRating,
                      countLabel:
                          '(${lnum(isDish ? dish.reviewCount : restaurant!.reviewCount)})',
                      imageUrl: isDish ? dish.photoUrl : restaurant!.photoUrl,
                      placeholderColor: colors[i % colors.length],
                      onTap: () => isDish
                          ? Get.to(() => DishDetails(dishId: dish.id))
                          : Get.to(
                              () => ResturantDetails(
                                restaurantId: restaurant!.id,
                              ),
                            ),
                      trailing: IconButton(
                        tooltip: l10n.removeFromSaved,
                        onPressed: () => controller.remove(place),
                        style: IconButton.styleFrom(
                          fixedSize: Size.square(44.r),
                          foregroundColor: AppColors.primary,
                        ),
                        icon: Icon(Icons.bookmark_rounded, size: 24.r),
                      ),
                    ),
                  );
                },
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
