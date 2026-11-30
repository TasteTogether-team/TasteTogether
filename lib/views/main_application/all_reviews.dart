// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/review_model.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/main_application/dish_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/widgets/common/app_back_button.dart';
import 'package:tastetogether/widgets/reviews/review_card.dart';

class AllReviews extends StatelessWidget {
  AllReviews({
    super.key,
    required this.title,
    this.dishId,
    this.restaurantId,
    this.totalCount,
  }) : assert(
         (dishId != null) != (restaurantId != null),
         'Provide either dishId or restaurantId, not both.',
       );

  final String title;
  final String? dishId;
  final String? restaurantId;

  final int? totalCount;

  bool get isDishReviews => dishId != null;

  late final DishViewModel? dishViewModel = isDishReviews
      ? Get.put(DishViewModel(), tag: dishId)
      : null;
  late final RestaurantViewModel? restaurantViewModel = isDishReviews
      ? null
      : Get.put(RestaurantViewModel(), tag: restaurantId);

  List<Review> get currentReviews => isDishReviews
      ? dishViewModel!.dishReviews.map(Review.fromDishReview).toList()
      : restaurantViewModel!.restaurantReviews
            .map(Review.fromRestaurantReview)
            .toList();

  bool get reviewsAreLoading =>
      isDishReviews ? dishViewModel!.isLoadingReviews.value : restaurantViewModel!.isReviewsLoading.value;

  void loadMoreReviews() {
    if (reviewsAreLoading) return;
    if (isDishReviews) {
      dishViewModel!.loadDishReviews(dishId!, loadMore: true);
      return;
    }
    final r = restaurantViewModel!;

    final fullPages = r.reviewsPage.value * r.reviewsLimit.value;
    if (r.restaurantReviews.length < fullPages) return;
    r.loadRestaurantReviews(
      restaurantId: restaurantId!,
      page: r.reviewsPage.value + 1,
      limit: r.reviewsLimit.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        leading: const AppBackButton(),
        title: Text(
          'Reviews',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      body: Obx(() {
        final reviews = currentReviews;
        final loading = reviewsAreLoading;
        if (reviews.isEmpty && loading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
              loadMoreReviews();
            }
            return false;
          },
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),

            itemCount: reviews.length + 1 + (loading ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Text(
                    '$title · ${totalCount ?? reviews.length} reviews',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              }
              if (i == reviews.length + 1) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: ReviewCard(review: reviews[i - 1]),
              );
            },
          ),
        );
      }),
    );
  }
}
