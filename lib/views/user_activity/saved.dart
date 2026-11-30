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

class Saved extends StatelessWidget {
  Saved({super.key});

  final SavedViewModel controller = Get.put(SavedViewModel());

  static const colors = [
    AppColors.photoPlaceholder2,
    AppColors.photoPlaceholder3,
    AppColors.fieldBorder,
    AppColors.photoPlaceholder1,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 16.w,
        title: Text(
          'Saved Places',
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.56,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Center(
              child: Obx(
                () => Text(
                  '${controller.places.length} saved',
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
              final list = controller.visible
                  .where((item) => item.restaurant != null || item.dish != null)
                  .toList();
              if (list.isEmpty && controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (list.isEmpty && controller.errorMessage.value.isNotEmpty) {
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.fetchSaved,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'Could not load saved places',
                      message: controller.errorMessage.value,
                      actionLabel: 'Try again',
                      onAction: controller.fetchSaved,
                    ),
                  ),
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
                    title: 'Nothing saved yet',
                    message: 'Tap the bookmark on any restaurant or dish and it will show up here.',
                    actionLabel: 'Explore restaurants',

                    onAction: () =>
                        Get.find<BottomNavbarViewModel>().changeIndex(1),
                  ),
                  ),
                );
              }
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.fetchSaved,

                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                      controller.loadMoreSaved();
                    }
                    return false;
                  },
                  child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
                itemCount: list.length + (controller.isLoadingMore.value ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == list.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: const Center(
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
                          ? 'Dish · ${dish.restaurantName}'
                          : (restaurant!.neighborhood.isEmpty
                              ? 'Restaurant'
                              : 'Restaurant · ${restaurant.neighborhood}'),
                      rating: isDish ? dish.avgRating : restaurant!.avgRating,
                      countLabel:
                          '(${isDish ? dish.reviewCount : restaurant!.reviewCount})',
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
                        tooltip: 'Remove from saved',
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
