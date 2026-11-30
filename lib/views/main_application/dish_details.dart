// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_details_model.dart';
import 'package:tastetogether/models/main_application/review_model.dart';
import 'package:tastetogether/viewmodels/main_application/dish_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/views/main_application/create_review.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/main_application/all_reviews.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';

import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/common/bottom_action_bar.dart';
import 'package:tastetogether/widgets/common/hero_sheet.dart';
import 'package:tastetogether/widgets/common/outlined_wide_button.dart';
import 'package:tastetogether/widgets/common/section_header.dart';
import 'package:tastetogether/widgets/dish_details/rating_summary_card.dart';
import 'package:tastetogether/widgets/reviews/review_card.dart';

class DishDetails extends StatelessWidget {
  DishDetails({super.key, required this.dishId});

  final String dishId;

  late final DishViewModel controller = createController();

  final RestaurantViewModel restaurantController = Get.put(
    RestaurantViewModel(),
  );

  DishViewModel createController() {
    final dishViewModel = Get.put(DishViewModel(), tag: dishId);

    Future.microtask(() async {
      dishViewModel.clearDishDetails();
      dishViewModel.clearDishReviews();
      dishViewModel.loadDishReviews(dishId);
      await dishViewModel.loadDishDetails(dishId);
      final restaurantId = dishViewModel.dishDetails.value?.restaurant.id ?? '';
      if (restaurantId.isNotEmpty) {
        await restaurantController.loadRestaurantDetails(restaurantId);
      }
    });
    return dishViewModel;
  }

  List<double> ratingShare(DishRatingDistributionModel d) {
    final counts = [
      d.fiveStars,
      d.fourStars,
      d.threeStars,
      d.twoStars,
      d.oneStar,
    ];
    final total = counts.fold<int>(0, (a, b) => a + b);
    if (total == 0) return List.filled(5, 0.0);
    return counts.map((c) => c / total).toList();
  }

  Widget buildStatusView() {
    final error = controller.detailsErrorMessage.value;
    final isLoading = controller.isLoadingDetails.value;
    final failed = error.isNotEmpty && !isLoading;

    return SafeArea(
      child: Stack(
        children: [
          Positioned(top: 8.h, left: 8.w, child: const AppBackButton()),
          Center(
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
                          onPressed: () => controller.loadDishDetails(dishId),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  )
                : const CircularProgressIndicator(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => Future.wait([
          controller.loadDishDetails(dishId),
          controller.refreshDishReviews(dishId),
        ]),
        child: SingleChildScrollView(

        physics: const AlwaysScrollableScrollPhysics(),
        child: Obx(() {
        final dish = controller.dishDetails.value;
        if (dish == null || dish.id != dishId) {
          return SizedBox(
            height: MediaQuery.sizeOf(context).height,
            child: buildStatusView(),
          );
        }
        final rd = restaurantController.restaurantDetails.value;
        final sameRestaurant = rd != null && rd.id == dish.restaurant.id;
        final cuisine = sameRestaurant ? rd.cuisine : '';

        return HeroSheet(
            photoLabel: dish.name,
            photoPrefix: 'Dish photo',
            imageUrl: dish.photoUrl,
            isSaved: controller.isDishSaved(dish.id),
            onBack: Get.back,
            onSave: () => controller.toggleSaveDish(dish.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dish.name,
                  style: TextStyle(
                    fontSize: 26.sp,
                    height: 32 / 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppColors.textPrimary,
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: Material(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16.r),
                      onTap: () => Get.to(
                        () => ResturantDetails(restaurantId: dish.restaurant.id),
                      ),
                      child: Container(
                        height: 64.h,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Row(
                          spacing: 12.w,
                          children: [
                            Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: AppColors.photoPlaceholder3,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 1.h,
                                children: [
                                  Text(
                                    dish.restaurant.name.isNotEmpty
                                        ? dish.restaurant.name
                                        : dish.restaurantName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Row(
                                    spacing: 4.w,
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 13.r,
                                        color: AppColors.textMuted,
                                      ),
                                      Text(
                                        cuisine,
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20.r,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 16.h),
                  child: RatingSummaryCard(
                    rating: dish.avgRating,
                    ratingCount: dish.reviewCount,
                    share: ratingShare(dish.ratingDistribution),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(top: 24.h),
                  child: SectionHeader(
                    title: 'Reviews of this dish',
                    trailingText: '${dish.reviewCount}',
                  ),
                ),

                ...controller.dishReviews
                    .take(3)
                    .map(Review.fromDishReview)
                    .map(
                      (review) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: ReviewCard(review: review),
                      ),
                    ),
                if (controller.dishReviews.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Center(
                      child: controller.isLoadingReviews.value
                          ? const CircularProgressIndicator(
                              color: AppColors.primary,
                            )
                          : Text(
                              controller.reviewsErrorMessage.value.isNotEmpty
                                  ? controller.reviewsErrorMessage.value
                                  : 'No reviews yet. Be the first to rate this dish.',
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
                    label: 'See all ${dish.reviewCount} reviews',
                    onPressed: () => Get.to(
                      () => AllReviews(
                        title: dish.name,
                        dishId: dish.id,
                        totalCount: dish.reviewCount,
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
      bottomNavigationBar: Obx(() {
        final dish = controller.dishDetails.value;
        return BottomActionBar(
          label: 'Rate this dish',
          icon: Icons.edit_outlined,
          onPressed: () async {
            final created = await Get.to(
              () => CreateReview(
                restaurantId: dish?.restaurant.id,
                dishId: dish?.id,
                restaurantName: dish?.restaurantName,
                dishName: dish?.name,
              ),
            );

            if (created != null) {
              controller.loadDishDetails(dishId);
              controller.refreshDishReviews(dishId);
            }
          },
        );
      }),
    );
  }
}
