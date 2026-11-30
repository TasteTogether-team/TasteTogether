// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/models/main_application/search_filters_model.dart';
import 'package:tastetogether/viewmodels/main_application/explore_viewmodel.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/main_application/search_results.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/explore/custom_searchfield.dart';
import 'package:tastetogether/widgets/search/filter_sheet.dart';
import 'package:tastetogether/widgets/common/chip_row.dart';
import 'package:tastetogether/widgets/explore/dish_card.dart';
import 'package:tastetogether/widgets/explore/nearby_tile.dart';
import 'package:tastetogether/widgets/explore/resturant_card.dart';
import 'package:tastetogether/widgets/common/section_header.dart';

class Explore extends StatelessWidget {
  Explore({super.key});

  final ExploreController controller = Get.put(ExploreController());

  @override
  Widget build(BuildContext context) {
    final cardWidth = MediaQuery.sizeOf(context).width * 0.59;
    final tileWidth = MediaQuery.sizeOf(context).width * 0.315;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.fetchExplore,
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 24.h),
          child: Column(
            spacing: 8.h,
            children: [

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SearchTextField(
                  controller: controller.searchController,
                  hintText: 'Search restaurants or dishes',
                  onSubmitted: (value) {
                    if (value.trim().isEmpty) return;
                    Get.to(() => SearchResults(query: value.trim()));
                  },
                  prefixIcon: ImageIcon(
                    const AssetImage('assets/icons/searchbar.png'),
                    size: 20.r,
                    color: AppColors.textMuted,
                  ),
                  suffixIcon: GestureDetector(

                    onTap: () async {
                      final filters = await FilterSheet.show(
                        const SearchFilters(),
                      );
                      if (filters != null) {
                        Get.to(
                          () => SearchResults(
                            query: controller.searchController.text.trim(),
                            filters: filters,
                          ),
                        );
                      }
                    },
                    child: Image.asset(
                      'assets/icons/filter.png',
                      width: 40.r,
                      height: 40.r,
                    ),
                  ),
                ),
              ),

              Obx(
                () => controller.isLoading.value && controller.restaurants.isEmpty
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: const LinearProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              Obx(() {
                final error = controller.errorMessage.value;
                if (error.isEmpty ||
                    controller.isLoading.value ||
                    controller.restaurants.isNotEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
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
                        onPressed: controller.fetchExplore,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                );
              }),

              Obx(
                () => ChipRow(
                  labels: controller.categories.toList(),
                  selectedIndex: controller.selectedCategory.value,
                  onSelected: controller.selectCategory,
                ),
              ),

              Column(
                spacing: 4.h,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 6.h,
                    ),
                    child: SectionHeader(
                      title: 'Popular restaurants',
                      trailingText: 'See all',
                      onTrailingTap: () =>
                          Get.to(() => SearchResults(initialFilter: 2)),
                    ),
                  ),
                  Obx(
                    () => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12.w,
                        children: [
                          for (final restaurant in controller.restaurants)
                            ConstrainedBox(
                              constraints: BoxConstraints.tightFor(
                                width: cardWidth,
                              ),
                              child: RestaurantCard(
                                restaurant: restaurant,
                                placeholderColor: AppColors.photoPlaceholder2,
                                onTap: () => Get.to(
                                  () => ResturantDetails(
                                    restaurantId: restaurant.id,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Column(
                spacing: 4.h,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 6.h,
                    ),
                    child: SectionHeader(
                      title: 'Trending dishes',
                      trailingText: 'See all',
                      onTrailingTap: () =>
                          Get.to(() => SearchResults(initialFilter: 1)),
                    ),
                  ),
                  Obx(
                    () => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12.w,
                        children: [
                          for (final dish in controller.dishes)
                            ConstrainedBox(
                              constraints: BoxConstraints.tightFor(
                                width: tileWidth,
                              ),
                              child: DishCard(
                                dish: dish,
                                placeholderColor: AppColors.photoPlaceholder2,
                                onTap: () =>
                                    Get.to(() => DishDetails(dishId: dish.id)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Column(
                spacing: 4.h,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 6.h,
                    ),
                    child: SectionHeader(
                      title: 'Nearby',
                      trailingText: 'See all',
                      onTrailingTap: () =>
                          Get.to(() => SearchResults(initialFilter: 2)),
                    ),
                  ),
                  Obx(
                    () => ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                      itemCount: controller.nearby.length,
                      itemBuilder: (context, i) => Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: NearbyTile(
                          restaurant: controller.nearby[i],
                          onTap: () => Get.to(
                            () => ResturantDetails(
                              restaurantId: controller.nearby[i].id,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
