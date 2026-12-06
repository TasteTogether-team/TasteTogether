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
import 'package:tastetogether/l10n/l10n_helpers.dart';

class ResturantDetails extends StatelessWidget {
  ResturantDetails({super.key, required this.restaurantId});

  final String restaurantId;

  late final RestaurantViewModel controller = initController();

  RestaurantViewModel initController() {
    // har restaurant ka apna controller (shared hota to doosre restaurant se
    // wapas aane par pehle wala spinner par atak jata)
    final vm = Get.put(RestaurantViewModel(), tag: restaurantId);
    // build ke dauran state change na ho (warna GetX / Flutter red error deta hai),
    // isliye pichla data saaf karna aur load, dono microtask mein
    Future.microtask(() {
      // pichle restaurant ka data na dikhe
      vm.clearRestaurantDetails();
      vm.clearRestaurantDishes();
      vm.clearRestaurantReviews();
      vm.loadRestaurantDetails(restaurantId);
      // "See all" ke liye poori dishes list
      vm.loadRestaurantDishes(restaurantId: restaurantId);
      vm.loadRestaurantReviews(restaurantId: restaurantId);
    });
    return vm;
  }

  /// Details aane tak dikhne wali screen
  Widget statusView() {
    return SafeArea(
      child: Stack(
        children: [
          PositionedDirectional(top: 8.h, start: 8.w, child: const AppBackButton()),
          Center(
            child: controller.isDetailsLoading.value
                ? CircularProgressIndicator(color: AppColors.primary)
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.couldNotLoadRestaurant,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              controller.loadRestaurantDetails(restaurantId),
                          child: Text(l10n.tryAgain),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  static List<Color> get dishColors => [
    AppColors.photoPlaceholder2, // #DCC5B3
    AppColors.photoPlaceholder3, // #C9A892
    AppColors.fieldBorder, // #D2B7A3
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
          // chhoti screen par bhi pull-to-refresh chale
          physics: const AlwaysScrollableScrollPhysics(),
          child: Obx(() {
            final resturant = controller.restaurantDetails.value;
            if (resturant == null || resturant.id != restaurantId) {
              // scroll view ke andar poori screen ki height ke saath
              return SizedBox(
                height: MediaQuery.sizeOf(context).height,
                child: statusView(),
              );
            }
            final subtitle = resturant.neighborhood.isEmpty
                ? resturant.cuisine
                : '${resturant.cuisine} · ${resturant.neighborhood}';

            return HeroSheet(
              photoLabel: resturant.name,
              photoPrefix: l10n.coverPhoto,
              imageUrl: resturant.photoUrl,
              isSaved: controller.isRestaurantSaved(
                resturant.id,
                resturant.isSaved,
              ),
              onBack: Get.back,
              onSave: () => controller.toggleSaveRestaurant(
                resturant.id,
                defaultValue: resturant.isSaved,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // name, cuisine, address
                  Text(
                    resturant.name,
                    style: TextStyle(
                      fontSize: 26.sp,
                      height: 32 / 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: tracking(-0.5),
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
                  if (resturant.address.isNotEmpty)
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
                              resturant.address,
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

                  // rating
                  Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: SizedBox(
                      height: 32.h,
                      child: Row(
                        spacing: 8.w,
                        children: [
                          Text(
                            lnum(resturant.avgRating.toStringAsFixed(1)),
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: tracking(-0.5),
                              color: AppColors.textPrimary,
                            ),
                          ),
                          StarRow(rating: resturant.avgRating, size: 16),
                          Flexible(
                            child: Text(
                              reviewsText(resturant.reviewCount),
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

                  // about
                  if (resturant.description.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Text(
                        resturant.description,
                        style: TextStyle(
                          fontSize: 15.sp,
                          height: 22 / 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                  // popular dishes
                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: SectionHeader(
                      title: l10n.popularDishes,
                      trailingText: l10n.seeAll,
                      onTrailingTap: () => Get.to(
                        () => AllDishes(
                          restaurantId: resturant.id,
                          restaurantName: resturant.name,
                        ),
                      ),
                    ),
                  ),
                  /*SPACER*/
                  // height fixed nahi: tile apne content ke hisaab se barhta hai
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    // sheet ke 16 padding se bahar tak scroll ho
                    clipBehavior: Clip.none,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12.w,
                      children: [
                        for (var i = 0; i < resturant.popularDishes.length; i++)
                          DishTile(
                            dish: resturant.popularDishes[i],
                            placeholderColor: dishColors[i % dishColors.length],
                            onTap: () => Get.to(
                              () => DishDetails(
                                dishId: resturant.popularDishes[i].id,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // reviews
                  Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: SectionHeader(
                      title: l10n.customerReviews,
                      trailingText: lnum(resturant.reviewCount),
                    ),
                  ),
                  // reviews: pehle 3, baqi "See all" mein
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
                            ?  CircularProgressIndicator(
                                color: AppColors.primary,
                              )
                            : Text(
                                l10n.noReviewsYetRestaurant,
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
                      label: l10n.seeAllReviews(resturant.reviewCount, lnum(resturant.reviewCount)),
                      onPressed: () => Get.to(
                        () => AllReviews(
                          title: resturant.name,
                          restaurantId: resturant.id,
                          restaurantController: controller,
                          totalCount: resturant.reviewCount,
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
        label: l10n.writeReviewTitle,
        icon: Icons.edit_outlined,
        onPressed: () async {
          final created = await Get.to(
            () => CreateReview(
              restaurantId: restaurantId,
              restaurantName: controller.restaurantDetails.value?.name,
            ),
          );
          // review publish hua: rating aur reviews dobara laao
          if (created != null) {
            controller.loadRestaurantDetails(restaurantId);
            controller.loadRestaurantReviews(restaurantId: restaurantId);
          }
        },
      ),
    );
  }
}
