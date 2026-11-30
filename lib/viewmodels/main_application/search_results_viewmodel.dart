// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/search_filters_model.dart';
import 'package:tastetogether/models/main_application/search_result_model.dart';
import 'package:tastetogether/viewmodels/main_application/dish_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/search_viewmodel.dart';

class SearchResultsViewModel extends GetxController {
  SearchResultsViewModel({
    String query = '',
    int initialFilter = 0,
    SearchFilters filters = const SearchFilters(),
  }) : queryController = TextEditingController(text: query),
       selectedFilter = initialFilter.obs,
       appliedFilters = filters.obs;

  static const List<String> filters = ['All', 'Dishes', 'Restaurants'];

  final TextEditingController queryController;
  final RxString query = ''.obs;
  final RxInt selectedFilter;

  final Rx<SearchFilters> appliedFilters;
  final RxList<SearchResult> results = <SearchResult>[].obs;

  final RxBool isLoading = false.obs;

  final RxString errorMessage = ''.obs;

  final SearchViewModel searchViewModel = SearchViewModel();
  final RestaurantViewModel restaurantViewModel = RestaurantViewModel();
  final DishViewModel dishViewModel = DishViewModel();

  final RxBool isLoadingMore = false.obs;

  static const int pageLimit = 20;
  int restaurantPage = 1;
  bool hasMoreRestaurants = true;
  bool hasMoreDishes = true;

  Timer? queryDebounce;

  int searchSequence = 0;

  String get countLabel {
    final n = filtered.length;
    final text = query.value;
    if (text.isNotEmpty) return '$n results for "$text"';
    switch (selectedFilter.value) {
      case 1:
        return '$n trending dishes';
      case 2:
        return '$n restaurants';
      default:
        return '$n results';
    }
  }

  List<SearchResult> get filtered {
    final f = appliedFilters.value;
    final list = results
        .where((r) {
          switch (selectedFilter.value) {
            case 1:
              return r.isDish;
            case 2:
              return !r.isDish;
            default:
              return true;
          }
        })
        .where((r) {
          return r.rating >= f.minRating;
        })
        .toList();

    if (f.sort == 1) list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  @override
  void onInit() {
    super.onInit();
    search();
  }

  void onQueryChanged(String _) {
    queryDebounce?.cancel();
    queryDebounce = Timer(const Duration(milliseconds: 450), search);
  }

  void selectFilter(int index) => selectedFilter.value = index;

  void applyFilters(SearchFilters filters) => appliedFilters.value = filters;

  Future<void> search() async {
    queryDebounce?.cancel();
    final seq = ++searchSequence;
    final text = queryController.text.trim();
    query.value = text;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      if (text.isEmpty) {
        restaurantPage = 1;
        await Future.wait([
          restaurantViewModel.loadRestaurants(limit: pageLimit),
          dishViewModel.loadTrendingDishes(),
        ]);
        if (seq != searchSequence) return;
        hasMoreRestaurants = restaurantViewModel.restaurants.length >= pageLimit;
        hasMoreDishes = dishViewModel.hasMoreTrending.value;
        results.assignAll(emptyQueryResults());
      } else {
        await searchViewModel.search(value: text, type: 'all');
        if (seq != searchSequence) return;
        errorMessage.value = searchViewModel.errorMessage.value;
        results.assignAll([
          ...searchViewModel.restaurants.map(SearchResult.fromSearchRestaurant),
          ...searchViewModel.dishes.map(SearchResult.fromSearchDish),
        ]);
      }
    } finally {
      if (seq == searchSequence) isLoading.value = false;
    }
  }

  List<SearchResult> emptyQueryResults() => [
    ...restaurantViewModel.restaurants.map(SearchResult.fromListItem),
    ...dishViewModel.trendingDishes.map(SearchResult.fromTrendingDish),
  ];

  Future<void> loadMore() async {
    if (query.value.isNotEmpty || isLoading.value || isLoadingMore.value) {
      return;
    }
    final wantRestaurants = selectedFilter.value != 1 && hasMoreRestaurants;
    final wantDishes = selectedFilter.value != 2 && hasMoreDishes;
    if (!wantRestaurants && !wantDishes) return;

    isLoadingMore.value = true;
    try {
      await Future.wait([
        if (wantRestaurants) loadMoreRestaurants(),
        if (wantDishes) loadMoreDishes(),
      ]);
      results.assignAll(emptyQueryResults());
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreRestaurants() async {
    final next = restaurantPage + 1;
    final before = restaurantViewModel.restaurants.length;
    await restaurantViewModel.loadRestaurants(page: next, limit: pageLimit);
    final added = restaurantViewModel.restaurants.length - before;
    if (added > 0) restaurantPage = next;
    hasMoreRestaurants = added >= pageLimit;
  }

  Future<void> loadMoreDishes() async {
    await dishViewModel.loadTrendingDishes(loadMore: true);
    hasMoreDishes = dishViewModel.hasMoreTrending.value;
  }

  void clearQuery() {
    queryController.clear();

    search();
  }

  @override
  void onClose() {
    queryDebounce?.cancel();
    queryController.dispose();
    super.onClose();
  }
}
