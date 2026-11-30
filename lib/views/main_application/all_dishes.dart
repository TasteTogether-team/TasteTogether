// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/result_tile.dart';

class AllDishes extends StatelessWidget {
  AllDishes({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  final String restaurantId;
  final String restaurantName;

  late final RestaurantViewModel controller = Get.put(
    RestaurantViewModel(),
    tag: restaurantId,
  );

  void loadMoreDishes() {
    if (controller.isDishesLoading.value) return;
    final loaded = controller.restaurantDishes.length;
    final fullPages = controller.dishesPage.value * controller.dishesLimit.value;
    if (loaded < fullPages) return;
    controller.loadRestaurantDishes(
      restaurantId: restaurantId,
      page: controller.dishesPage.value + 1,
      limit: controller.dishesLimit.value,
    );
  }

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
        leading: const AppBackButton(),
        title: Text(
          'Popular dishes',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      body: Obx(() {
        final dishes = controller.restaurantDishes;
        if (dishes.isEmpty && controller.isDishesLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
              loadMoreDishes();
            }
            return false;
          },
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            itemCount:
                dishes.length + 1 + (controller.isDishesLoading.value ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Text(
                    '$restaurantName · ${dishes.length} dishes',
                    style: TextStyle(fontSize: 14.sp, color: AppColors.textMuted),
                  ),
                );
              }
              if (i == dishes.length + 1) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              final dish = dishes[i - 1];
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: ResultTile(
                  name: dish.name,
                  subtitle: restaurantName,
                  rating: dish.avgRating,
                  countLabel: '(${dish.reviewCount})',
                  imageUrl: dish.photoUrl,
                  placeholderColor: colors[(i - 1) % colors.length],
                  onTap: () => Get.to(() => DishDetails(dishId: dish.id)),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
