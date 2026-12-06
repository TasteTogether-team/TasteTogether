// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/models/main_application/feedapimodels/explorefeed_model.dart';

import 'package:tastetogether/theme/appcolors.dart';

import '../home_feed/photo_placeholder.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class DishCard extends StatelessWidget {
  final ExploreDishModel dish;
  final Color? placeholderColor; // null ho to PhotoPlaceholder ka default (photoPlaceholder2)
  final VoidCallback? onTap;

  const DishCard({
    super.key,
    required this.dish,
    this.placeholderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo (124 : 104, radius 14)
          AspectRatio(
            aspectRatio: 124 / 104,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: PhotoPlaceholder(
                imageUrl: dish.photoUrl,
                placeholderColor: placeholderColor,
                iconSize: 22,
                spacing: 4,
                fontSize: 10,
              ),
            ),
          ),

          // Dish ka naam (photo ke baad 6)
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Text(
              dish.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          // Restaurant ka naam
          Text(
            dish.restaurantName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.sp,
              height: 16 / 12,
              color: AppColors.textMuted,
            ),
          ),

          // Rating (upar 2)
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Row(
              spacing: 3.w,
              children: [
                Icon(Icons.star_rounded, size: 12.r, color: AppColors.primary),
                Text(
                  lnum(dish.avgRating.toStringAsFixed(1)),
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
