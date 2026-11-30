// ignore_for_file: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:tastetogether/models/main_application/feedapimodels/explorefeed_model.dart';
import 'package:tastetogether/viewmodels/main_application/explorefeed_viewmodel.dart';

class ExploreController extends GetxController {
  final categories = <String>['All'].obs;
  final RxInt selectedCategory = 0.obs;

  final restaurants = <ExploreRestaurantModel>[].obs;
  final dishes = <ExploreDishModel>[].obs;
  final nearby = <ExploreRestaurantModel>[].obs;

  final RxBool isLoading = false.obs;

  final RxString errorMessage = ''.obs;

  final ExploreFeedViewModel exploreFeedViewModel = ExploreFeedViewModel();

  List<ExploreRestaurantModel> allRestaurants = [];

  final TextEditingController searchController = TextEditingController();

  String baseCuisine(String s) => s.split('·').first.trim();

  @override
  void onInit() {
    super.onInit();
    fetchExplore();
  }

  Future<void> fetchExplore() async {
    isLoading.value = true;
    try {
      await exploreFeedViewModel.fetchExploreFeed();
      errorMessage.value = exploreFeedViewModel.errorMessage.value;
      if (errorMessage.value.isNotEmpty) {
        Get.snackbar(
          'Oops',
          errorMessage.value,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final bases = <String>{};
      for (final c in exploreFeedViewModel.categories) {
        final b = baseCuisine(c);
        if (b.isNotEmpty) bases.add(b);
      }
      categories.assignAll(['All', ...bases]);
      selectedCategory.value = 0;
      allRestaurants = exploreFeedViewModel.popularRestaurants.toList();
      restaurants.assignAll(allRestaurants);
      dishes.assignAll(exploreFeedViewModel.trendingDishes);
      nearby.assignAll(exploreFeedViewModel.nearby);
    } finally {
      isLoading.value = false;
    }
  }

  void selectCategory(int index) {
    selectedCategory.value = index;
    if (index == 0) {
      restaurants.assignAll(allRestaurants);
    } else {
      final category = categories[index].toLowerCase();
      restaurants.assignAll(
        allRestaurants.where((r) => baseCuisine(r.cuisine).toLowerCase() == category),
      );
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
