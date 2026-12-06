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
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// "See all N reviews" (Restaurant details aur Dish details dono se).
///
/// Dish ke liye [dishId] + [dishController], restaurant ke liye [restaurantId]
/// + [restaurantController] do. Controller details screen se seedha aata hai
/// (GetX registry mein tag se dhoondhna band), is liye wahi list dikhti hai
/// jo details screen par 3 reviews dikha rahi hai. Agar list khali ho to ye
/// screen khud load kar leti hai, aur scroll par agle pages aate hain.
class AllReviews extends StatelessWidget {
  const AllReviews({
    super.key,
    required this.title,
    this.dishId,
    this.dishController,
    this.restaurantId,
    this.restaurantController,
    this.totalCount,
  }) : assert(
         (dishId != null && dishController != null) !=
             (restaurantId != null && restaurantController != null),
         'dish (id + controller) ya restaurant (id + controller) mein se sirf aik do',
       );

  /// restaurant ya dish ka naam
  final String title;

  final String? dishId;
  final DishViewModel? dishController;

  final String? restaurantId;
  final RestaurantViewModel? restaurantController;

  /// Header ke liye API ka total count (nahi to ab tak load hue reviews)
  final int? totalCount;

  bool get _isDish => dishController != null;

  List<Review> get _reviews => _isDish
      ? dishController!.dishReviews.map(Review.fromDishReview).toList()
      : restaurantController!.restaurantReviews
            .map(Review.fromRestaurantReview)
            .toList();

  bool get _isLoading => _isDish
      ? dishController!.isLoadingReviews.value
      : restaurantController!.isReviewsLoading.value;

  // Controller ki list khali ho (details se load na hui ho) to yahin load karo
  void _ensureLoaded() {
    Future.microtask(() {
      if (_isDish) {
        final d = dishController!;
        if (d.dishReviews.isEmpty && !d.isLoadingReviews.value) {
          d.loadDishReviews(dishId!);
        }
      } else {
        final r = restaurantController!;
        if (r.restaurantReviews.isEmpty && !r.isReviewsLoading.value) {
          r.loadRestaurantReviews(restaurantId: restaurantId!);
        }
      }
    });
  }

  void _loadMore() {
    if (_isLoading) return;
    if (_isDish) {
      dishController!.loadDishReviews(dishId!, loadMore: true);
      return;
    }
    final r = restaurantController!;
    // agla page tab hai jab ab tak ke saare pages poore bhare hon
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
    _ensureLoaded();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        leading: const AppBackButton(),
        title: Text(
          l10n.reviews,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: tracking(-0.2),
          ),
        ),
      ),
      body: Obx(() {
        final reviews = _reviews;
        final loading = _isLoading;
        if (reviews.isEmpty && loading) {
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
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            // header + reviews + (agla page load ho raha ho to spinner)
            itemCount: reviews.length + 1 + (loading ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == 0) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Text(
                    '$title · ${reviewsText(totalCount ?? reviews.length)}',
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
                  child:  Center(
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

