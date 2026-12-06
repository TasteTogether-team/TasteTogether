// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/viewmodels/main_application/createreview_viewmodel.dart';
import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_dishes_model.dart';
import 'package:tastetogether/widgets/create_review/labeled_field.dart';
import 'package:tastetogether/widgets/create_review/photo_tiles.dart';
import 'package:tastetogether/widgets/create_review/star_rating_picker.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class CreateReview extends StatelessWidget {
  CreateReview({
    super.key,
    this.restaurantId,
    this.dishId,
    this.restaurantName,
    this.dishName,
  });

  final String? restaurantId;
  final String? dishId;
  final String? restaurantName;
  final String? dishName;

  late final CreateReviewViewModel controller = Get.put(
    CreateReviewViewModel(
      restaurantId: restaurantId,
      dishId: dishId,
      restaurantName: restaurantName,
      dishName: dishName,
    ),
  );

  /// Keyboard khulne par bhi list dikhti rahe: sheet ki height keyboard ke
  /// hisaab se kam ho jati hai.
  double _sheetHeight(BuildContext sheetContext, double fraction) {
    final media = MediaQuery.of(sheetContext);
    final available =
        media.size.height - media.viewInsets.bottom - media.padding.top - 48.h;
    final wanted = media.size.height * fraction;
    return wanted < available ? wanted : available;
  }

  Future<void> _showPickerSheet(
    BuildContext context, {
    required double heightFactor,
    required Widget Function(BuildContext sheetContext) builder,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22.r),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 16.h),
              child: SizedBox(
                height: _sheetHeight(sheetContext, heightFactor),
                child: builder(sheetContext),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sheetMessage(String text) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: 14.sp,
        ),
      ),
    );
  }

  Future<void> showRestaurantPicker(BuildContext context) async {
    controller.resetRestaurantSearch();

    await _showPickerSheet(
      context,
      heightFactor: 0.72,
      builder: (sheetContext) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.selectRestaurantTitle,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),

            TextField(
              autofocus: true,
              onChanged: controller.searchRestaurants,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: l10n.searchRestaurant,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: BorderSide(color: AppColors.fieldBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide:  BorderSide(color: AppColors.fieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide:  BorderSide(color: AppColors.primary),
                ),
              ),
            ),

            SizedBox(height: 12.h),

            Expanded(
              child: Obx(() {
                if (controller.isSearchingRestaurants.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.searchError.value.isNotEmpty) {
                  return _sheetMessage(controller.searchError.value);
                }

                if (controller.restaurantResults.isEmpty) {
                  final query = controller.restaurantQuery.value;

                  return _sheetMessage(
                    query.isEmpty
                        ? l10n.searchForRestaurant
                        : l10n.noRestaurantsFoundFor(query),
                  );
                }

                return ListView.separated(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: controller.restaurantResults.length,
                  separatorBuilder: (_, _) => Divider(
                    color: AppColors.fieldBorder,
                    height: 1.h,
                  ),
                  itemBuilder: (_, index) {
                    final restaurant = controller.restaurantResults[index];

                    return RestaurantPickerTile(
                      restaurant: restaurant,
                      onTap: () {
                        controller.selectRestaurant(restaurant);
                        Navigator.pop(sheetContext);
                      },
                    );
                  },
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Future<void> showDishPicker(BuildContext context) async {
    if (controller.selectedRestaurantId.value == null) {
      AppSnack.info(
        l10n.pleaseSelectRestaurantFirst,
        title: l10n.selectRestaurantSnack,
        position: SnackPosition.TOP,
      );
      return;
    }

    final scrollController = ScrollController();

    // List ke end ke qareeb pahunchne par agle dishes load hon.
    scrollController.addListener(() {
      if (!scrollController.hasClients) return;

      final position = scrollController.position;

      if (position.pixels >= position.maxScrollExtent - 120) {
        controller.loadMoreDishes();
      }
    });

    await _showPickerSheet(
      context,
      heightFactor: 0.65,
      builder: (sheetContext) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.selectDishTitle,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),

            Expanded(
              child: Obx(() {
                if (controller.isLoadingDishes.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.dishError.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.dishError.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        TextButton(
                          onPressed: () {
                            final id = controller.selectedRestaurantId.value;
                            if (id != null) {
                              controller.loadDishes(id);
                            }
                          },
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }

                if (controller.dishes.isEmpty) {
                  return _sheetMessage(l10n.noDishesFound);
                }

                final loadingMore = controller.isLoadingMoreDishes.value;

                return ListView.separated(
                  controller: scrollController,
                  itemCount: controller.dishes.length + (loadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => Divider(
                    color: AppColors.fieldBorder,
                    height: 1.h,
                  ),
                  itemBuilder: (_, index) {
                    if (index >= controller.dishes.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final dish = controller.dishes[index];

                    return DishPickerTile(
                      dish: dish,
                      onTap: () {
                        controller.selectDish(dish);
                        Navigator.pop(sheetContext);
                      },
                    );
                  },
                );
              }),
            ),
          ],
        );
      },
    );

    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 56.h,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Transform.translate(
                            offset: Offset(isUrdu ? 8.w : -8.w, 0),
                            child: IconButton(
                              onPressed: Get.back,
                              constraints: BoxConstraints.tightFor(
                                width: 44.r,
                                height: 44.r,
                              ),
                              padding: EdgeInsets.zero,
                              icon: Icon(
                                Icons.close,
                                size: 24.r,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),

                      Text(
                        l10n.writeReviewTitle,
                        style: TextStyle(
                          fontSize: 28.sp,
                          height: 36 / 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: tracking(-0.5),
                          color: AppColors.textPrimary,
                        ),
                      ),

                      SizedBox(height: 16.h),

                      Column(
                        spacing: 12.h,
                        children: [
                          LabeledField(
                            label: l10n.restaurant,
                            child: IconTextField(
                              controller: controller.restaurantController,
                              icon: Icons.search_rounded,
                              hintText: l10n.searchRestaurant,
                              readOnly: true,
                              onTap: () => showRestaurantPicker(context),
                            ),
                          ),

                          Obx(
                            () => LabeledField(
                              label: l10n.dishName,
                              child: IconTextField(
                                controller: controller.dishController,
                                icon: Icons.restaurant_menu_rounded,
                                hintText: controller.selectedRestaurantId.value ==
                                        null
                                    ? l10n.selectRestaurantFirst
                                    : l10n.selectDishHint,
                                readOnly: true,
                                enabled: controller.selectedRestaurantId.value !=
                                    null,
                                onTap: () => showDishPicker(context),
                              ),
                            ),
                          ),

                          LabeledField(
                            label: l10n.yourRating,
                            child: Obx(
                              () => StarRatingPicker(
                                rating: controller.rating.value,
                                label: controller.ratingLabel,
                                onChanged: controller.setRating,
                              ),
                            ),
                          ),

                          LabeledField(
                            label: l10n.yourReview,
                            child: SizedBox(
                              height: 112.h,
                              child: Stack(
                                children: [
                                  TextField(
                                    controller: controller.reviewController,
                                    expands: true,
                                    maxLines: null,
                                    minLines: null,
                                    textAlignVertical: TextAlignVertical.top,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    cursorColor: AppColors.primary,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(
                                        CreateReviewViewModel.maxReviewLength,
                                      ),
                                    ],
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      height: 22 / 15,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          l10n.tellOthers,
                                      hintStyle: TextStyle(
                                        fontSize: 15.sp,
                                        color: AppColors.textMuted,
                                      ),
                                      filled: true,
                                      fillColor: AppColors.surface,
                                      contentPadding: EdgeInsets.fromLTRB(
                                        16.w,
                                        14.h,
                                        16.w,
                                        28.h,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        borderSide:  BorderSide(
                                          color: AppColors.fieldBorder,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        borderSide:  BorderSide(
                                          color: AppColors.primary,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    end: 14.w,
                                    bottom: 8.h,
                                    child: Obx(
                                      () => Text(
                                        '${lnum(controller.reviewText.value.length)} / ${lnum(CreateReviewViewModel.maxReviewLength)}',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          LabeledField(
                            label: l10n.photo,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Obx(
                                () => Wrap(
                                  spacing: 12.w,
                                  runSpacing: 12.h,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < controller.photos.length;
                                      i++
                                    )
                                      SelectedPhotoTile(
                                        path: controller.photos[i].path,
                                        onRemove: () =>
                                            controller.removePhoto(i),
                                      ),
                                    if (controller.photos.length <
                                        CreateReviewViewModel.maxPhotos)
                                      AddPhotoTile(
                                        onTap: controller.addPhoto,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
                child: Obx(
                  () => FilledButton(
                    onPressed: controller.canSubmit
                        ? controller.publishReview
                        : null,
                    child: controller.isSubmitting.value
                        ? SizedBox(
                            width: 20.r,
                            height: 20.r,
                            child:  CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.surface,
                            ),
                          )
                        : Text(
                            l10n.publishReview,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RestaurantPickerTile extends StatelessWidget {
  const RestaurantPickerTile({super.key, 
    required this.restaurant,
    required this.onTap,
  });

  final SearchRestaurantModel restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
      leading: CircleAvatar(
        backgroundColor: AppColors.fieldBorder,
        child:  Icon(
          Icons.restaurant,
          color: AppColors.primary,
        ),
      ),
      title: Text(
        restaurant.name,
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        restaurant.cuisine.isNotEmpty
            ? restaurant.cuisine
            : restaurant.neighborhood,
        style: TextStyle(
          fontSize: 12.sp,
          color: AppColors.textMuted,
        ),
      ),
      onTap: onTap,
    );
  }
}

class DishPickerTile extends StatelessWidget {
  const DishPickerTile({super.key, 
    required this.dish,
    required this.onTap,
  });

  final RestaurantDishModel dish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(vertical: 4.h),
      leading: CircleAvatar(
        backgroundColor: AppColors.fieldBorder,
        child:  Icon(
          Icons.restaurant_menu,
          color: AppColors.primary,
        ),
      ),
      title: Text(
        dish.name,
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        reviewsText(dish.reviewCount),
        style: TextStyle(
          fontSize: 12.sp,
          color: AppColors.textMuted,
        ),
      ),
      onTap: onTap,
    );
  }
}