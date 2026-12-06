// ignore_for_file: deprecated_member_use
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';

import 'package:tastetogether/models/main_application/feedapimodels/explorefeed_model.dart';
import 'package:tastetogether/viewmodels/main_application/explorefeed_viewmodel.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Explore screen ka controller. Data API wale ExploreFeedViewModel se aata hai,
/// category chip ka filter yahan hai.
class ExploreController extends GetxController {
  /// Chips: pehla "All", baaki sirf cuisine ka naam (API "Indian · Curry House" bhejti
  /// hai, yahan sirf "Indian" dikhta hai, duplicate nahi).
  final categories = <String>['All'].obs;
  final RxInt selectedCategory = 0.obs;

  /// Popular restaurants (category chip se filter hoti hain)
  final restaurants = <ExploreRestaurantModel>[].obs;
  final dishes = <ExploreDishModel>[].obs;
  final nearby = <ExploreRestaurantModel>[].obs;

  /// true jab tak data aa raha hai
  final RxBool isLoading = false.obs;

  /// Feed load na ho to message
  final RxString errorMessage = ''.obs;

  // Registered controller nahi, sirf is screen ka apna helper
  final ExploreFeedViewModel _feed = ExploreFeedViewModel();

  /// API se aayi poori popular list (filter se pehle)
  List<ExploreRestaurantModel> _allRestaurants = [];

  /// Search box ka text (Filters lagate waqt likha hua text na kho jaye)
  final TextEditingController searchController = TextEditingController();

  /// "Indian · Curry House" -> "Indian"
  String _base(String s) => s.split('·').first.trim();

  @override
  void onInit() {
    super.onInit();
    fetchExplore();
  }

  /// Screen khulte waqt aur pull to refresh
  Future<void> fetchExplore() async {
    isLoading.value = true;
    try {
      await _feed.fetchExploreFeed();
      errorMessage.value = _feed.errorMessage.value;
      if (errorMessage.value.isNotEmpty) {
        AppSnack.error(errorMessage.value, title: l10n.oops);
        return;
      }

      final bases = <String>{};
      for (final c in _feed.categories) {
        final b = _base(c);
        if (b.isNotEmpty) bases.add(b);
      }
      categories.assignAll(['All', ...bases]);
      selectedCategory.value = 0;
      _allRestaurants = _feed.popularRestaurants.toList();
      restaurants.assignAll(_allRestaurants);
      dishes.assignAll(_feed.trendingDishes);
      nearby.assignAll(_feed.nearby);
    } finally {
      isLoading.value = false;
    }
  }

  /// "All" par sab, warna sirf us cuisine ke popular restaurants.
  void selectCategory(int index) {
    selectedCategory.value = index;
    if (index == 0) {
      restaurants.assignAll(_allRestaurants);
    } else {
      final category = categories[index].toLowerCase();
      restaurants.assignAll(
        _allRestaurants.where((r) => _base(r.cuisine).toLowerCase() == category),
      );
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
