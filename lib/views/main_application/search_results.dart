// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/models/main_application/search_filters_model.dart';
import 'package:tastetogether/models/main_application/search_result_model.dart';

import 'package:tastetogether/viewmodels/main_application/search_results_viewmodel.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/main_application/dish_details.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';
//import 'package:tastetogether/viewmodels/main_application_models/search_results_viewmodel/search_results_view_model.dart';
import 'package:tastetogether/widgets/common/chip_row.dart';
import 'package:tastetogether/widgets/common/result_tile.dart';
import 'package:tastetogether/widgets/search/filter_sheet.dart';
import 'package:tastetogether/widgets/search/search_input_bar.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class SearchResults extends StatelessWidget {
  SearchResults({
    super.key,
    this.query = '',
    this.initialFilter = 0,
    this.filters = const SearchFilters(),
  });

  final String query;

  /// "See all" se aaye to Restaurants / Dishes chip pehle se select
  final int initialFilter;

  /// Explore ke Filters sheet se aaye hue filters
  final SearchFilters filters;

  late final SearchResultsViewModel controller = Get.put(
    SearchResultsViewModel(
      query: query,
      initialFilter: initialFilter,
      filters: filters,
    ),
  );

  static List<Color> get colors => [
    AppColors.fieldBorder, // #D2B7A3
    AppColors.photoPlaceholder3, // #C9A892
    AppColors.photoPlaceholder2, // #DCC5B3
    AppColors.photoPlaceholder1, // #E2CDBD
  ];

  void open(SearchResult r) {
    if (r.isDish) {
      Get.to(() => DishDetails(dishId: r.id));
    } else {
      Get.to(() => ResturantDetails(restaurantId: r.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SearchInputBar(
              controller: controller.queryController,
              onBack: Get.back,
              onClear: controller.clearQuery,
              onSubmitted: (_) => controller.search(),
              onChanged: controller.onQueryChanged,
            ),

            // filter chips
            Obx(
              () => ChipRow(
                labels: SearchResultsViewModel.filters,
                selectedIndex: controller.selectedFilter.value,
                onSelected: controller.selectFilter,
              ),
            ),

            // count + sort
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 0),
              child: SizedBox(
                height: 36.h,
                child: Row(
                  spacing: 12.w,
                  children: [
                    // lamba query aaye to ... lag jaye, Row phate nahi
                    Expanded(
                      child: Obx(
                        () => Text(
                          controller.countLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final result = await FilterSheet.show(
                          controller.appliedFilters.value,
                          sortOnly: true,
                        );
                        if (result != null) controller.applyFilters(result);
                      },
                      child: Row(
                        spacing: 4.w,
                        children: [
                          Obx(
                            () => Text(
                              SearchFilters.sortOptions[controller
                                  .appliedFilters
                                  .value
                                  .sort],
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16.r,
                            color: AppColors.primaryDeep,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // results
            Expanded(
              child: Obx(() {
                final list = controller.filtered;
                if (list.isEmpty && controller.isLoading.value) {
                  return  Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (list.isEmpty) {
                  final error = controller.errorMessage.value;
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          error.isEmpty ? l10n.noResultsFound : error,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (error.isNotEmpty)
                          TextButton(
                            onPressed: controller.search,
                            child: Text(l10n.tryAgain),
                          ),
                      ],
                    ),
                  );
                }
                return NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                      controller.loadMore();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                    itemCount:
                        list.length + (controller.isLoadingMore.value ? 1 : 0),
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (_, i) {
                      if (i == list.length) {
                        return  Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }
                      return ResultTile(
                        badge: list[i].isDish ? l10n.dish : l10n.restaurant,
                        name: list[i].name,
                        subtitle: list[i].subtitle,
                        rating: list[i].rating,
                        countLabel: list[i].countLabel,
                        imageUrl: list[i].photoUrl,
                        placeholderColor: colors[i % colors.length],
                        onTap: () => open(list[i]),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}