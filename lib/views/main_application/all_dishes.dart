// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/result_tile.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Restaurant details ke "Popular dishes" ka "See all"
class AllDishes extends StatelessWidget {
  AllDishes({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  final String restaurantId;
  final String restaurantName;

  // Restaurant Details wala hi controller: dishes wahan load ho chuki hoti hain
  late final RestaurantViewModel controller = Get.put(
    RestaurantViewModel(),
    tag: restaurantId,
  );

  /// agla page tab hai jab ab tak ke saare pages poore bhare hon
  void _loadMore() {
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
        leading: const AppBackButton(),
        title: Text(
          l10n.popularDishes,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(-0.2),
          ),
        ),
      ),
      body: Obx(() {
        final dishes = controller.restaurantDishes;
        if (dishes.isEmpty && controller.isDishesLoading.value) {
          return  Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
              _loadMore();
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
                    '$restaurantName · ${l10n.dishesCount(dishes.length, lnum(dishes.length))}',
                    style: TextStyle(fontSize: 14.sp, color: AppColors.textMuted),
                  ),
                );
              }
              if (i == dishes.length + 1) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child:  Center(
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
                  countLabel: '(${lnum(dish.reviewCount)})',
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
