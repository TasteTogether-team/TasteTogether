// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/views/main_application/all_dishes.dart';
import 'package:tastetogether/views/main_application/create_review.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:tastetogether/views/main_application/all_reviews.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/review_model.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/bottom_action_bar.dart';
import 'package:tastetogether/widgets/common/hero_sheet.dart';
import 'package:tastetogether/widgets/common/outlined_wide_button.dart';
import 'package:tastetogether/widgets/common/section_header.dart';
import 'package:tastetogether/widgets/common/star_row.dart';
import 'package:tastetogether/widgets/restaurant_details/dish_tile.dart';
import 'package:tastetogether/widgets/reviews/review_card.dart';

class ResturantDetails extends StatelessWidget {
  ResturantDetails({super.key, required this.restaurantId});

  final String restaurantId;

  late final RestaurantViewModel controller = createController();

  RestaurantViewModel createController() {
    final restaurantViewModel = Get.put(RestaurantViewModel(), tag: restaurantId);

    Future.microtask(() {
      restaurantViewModel.clearRestaurantDetails();
      restaurantViewModel.clearRestaurantDishes();
      restaurantViewModel.clearRestaurantReviews();
      restaurantViewModel.loadRestaurantDetails(restaurantId);

      restaurantViewModel.loadRestaurantDishes(restaurantId: restaurantId);
      restaurantViewModel.loadRestaurantReviews(restaurantId: restaurantId);
    });
    return restaurantViewModel;
  }

  Widget buildStatusView() {
    return SafeArea(
      child: Stack(
        children: [
          Positioned(top: 8.h, left: 8.w, child: const AppBackButton()),
          Center(
            child: controller.isDetailsLoading.value
                ? const CircularProgressIndicator(color: AppColors.primary)
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Could not load this restaurant.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              controller.loadRestaurantDetails(restaurantId),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static const dishColors = [
    AppColors.photoPlaceholder2,
    AppColors.photoPlaceholder3,
    AppColors.fieldBorder,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => Future.wait([
          controller.loadRestaurantDetails(restaurantId),
          controller.loadRestaurantDishes(restaurantId: restaurantId),
          controller.loadRestaurantReviews(restaurantId: restaurantId),
        ]),
        child: SingleChildScrollView(

          physics: const AlwaysScrollableScrollPhysics(),
          child: Obx(() {
            final r = controller.restaurantDetails.value;
            if (r == null || r.id != restaurantId) {
              return SizedBox(
                height: MediaQuery.sizeOf(context).height,
                child: buildStatusView(),
              );
            }
            final subtitle = r.neighborhood.isEmpty
                ? r.cuisine
                : '${r.cuisine} · ${r.neighborhood}';

            return HeroSheet(
              photoLabel: r.name,
              photoPrefix: 'Cover photo',
              imageUrl: r.photoUrl,
              isSaved: controller.isRestaurantSaved(r.id, r.isSaved),
              onBack: Get.back,
              onSave: () => controller.toggleSaveRestaurant(
                r.id,
                defaultValue: r.isSaved,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    r.name,
                    style: TextStyle(
                      fontSize: 26.sp,
                      height: 32 / 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 2.h),
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 15.sp,
                        height: 22 / 15,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  if (r.address.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Row(
                        spacing: 6.w,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16.r,
                            color: AppColors.textMuted,
                          ),
                          Expanded(
                            child: Text(
                              r.address,
                              style: TextStyle(
                                fontSize: 14.sp,
                                height: 20 / 14,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: SizedBox(
                      height: 32.h,
                      child: Row(
                        spacing: 8.w,
                        children: [
                          Text(
                            r.avgRating.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          StarRow(rating: r.avgRating, size: 16),
                          Flexible(
                            child: Text(
                              '${r.reviewCount} reviews',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (r.description.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Text(
                        r.description,
                        style: TextStyle(
                          fontSize: 15.sp,
                          height: 22 / 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: SectionHeader(
                      title: 'Popular dishes',
                      trailingText: 'See all',
                      onTrailingTap: () => Get.to(
                        () => AllDishes(
                          restaurantId: r.id,
                          restaurantName: r.name,
                        ),
                      ),
                    ),
                  ),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    clipBehavior: Clip.none,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12.w,
                      children: [
                        for (var i = 0; i < r.popularDishes.length; i++)
                          DishTile(
                            dish: r.popularDishes[i],
                            placeholderColor: dishColors[i % dishColors.length],
                            onTap: () => Get.to(
                              () => DishDetails(dishId: r.popularDishes[i].id),
                            ),
                          ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: SectionHeader(
                      title: 'Customer reviews',
                      trailingText: '${r.reviewCount}',
                    ),
                  ),

                  ...controller.restaurantReviews
                      .take(3)
                      .map(Review.fromRestaurantReview)
                      .map(
                        (review) => Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: ReviewCard(review: review),
                        ),
                      ),
                  if (controller.restaurantReviews.isEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Center(
                        child: controller.isReviewsLoading.value
                            ? const CircularProgressIndicator(
                                color: AppColors.primary,
                              )
                            : Text(
                                'No reviews yet. Be the first to review this restaurant.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.textMuted,
                                ),
                              ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: OutlinedWideButton(
                      label: 'See all ${r.reviewCount} reviews',
                      onPressed: () => Get.to(
                        () => AllReviews(
                          title: r.name,
                          restaurantId: r.id,
                          totalCount: r.reviewCount,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        label: 'Write a Review',
        icon: Icons.edit_outlined,
        onPressed: () async {
          final created = await Get.to(
            () => CreateReview(
              restaurantId: restaurantId,
              restaurantName: controller.restaurantDetails.value?.name,
            ),
          );

          if (created != null) {
            controller.loadRestaurantDetails(restaurantId);
            controller.loadRestaurantReviews(restaurantId: restaurantId);
          }
        },
      ),
    );
  }
}
