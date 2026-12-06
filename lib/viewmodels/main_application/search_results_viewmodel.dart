// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/search_filters_model.dart';
import 'package:tastetogether/models/main_application/search_result_model.dart';
import 'package:tastetogether/viewmodels/main_application/dish_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/resturant_viewmodel.dart';
import 'package:tastetogether/viewmodels/main_application/search_viewmodel.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Search Results screen ka controller: chips, filters aur text field yahan hain,
/// data API wale SearchViewModel / RestaurantViewModel / DishViewModel se aata hai.
/// Text likha ho to search API (isme page / limit nahi), khali ho to
/// restaurants list aur trending dishes (dono page / limit ke saath, scroll par agla page).
class SearchResultsViewModel extends GetxController {
  SearchResultsViewModel({
    String query = '',
    int initialFilter = 0,
    SearchFilters filters = const SearchFilters(),
  }) : queryController = TextEditingController(text: query),
       selectedFilter = initialFilter.obs,
       appliedFilters = filters.obs;

  static List<String> get filters =>
      [l10n.all, l10n.dishes, l10n.restaurants];

  final TextEditingController queryController;
  final RxString query = ''.obs;
  final RxInt selectedFilter;

  /// Filter sheet se aaye hue sort / min rating
  final Rx<SearchFilters> appliedFilters;
  final RxList<SearchResult> results = <SearchResult>[].obs;

  /// true jab tak results aa rahe hain
  final RxBool isLoading = false.obs;

  /// Search fail ho to message (list khali hone par screen par dikhta hai)
  final RxString errorMessage = ''.obs;

  // Registered controllers nahi, sirf is screen ke apne helpers
  final SearchViewModel _search = SearchViewModel();
  final RestaurantViewModel _restaurants = RestaurantViewModel();
  final DishViewModel _dishes = DishViewModel();

  /// agla page load ho raha ho to list ke neeche spinner
  final RxBool isLoadingMore = false.obs;

  static const int _pageLimit = 20;
  int _restaurantPage = 1;
  bool _hasMoreRestaurants = true;
  bool _hasMoreDishes = true;

  /// Likhte waqt har key par search na ho, isliye rukti hai
  Timer? _debounce;

  /// Purani (der se aayi) request nayi ke results na badle
  int _searchSeq = 0;

  /// "N results for ..." wali line. Khali query par chip ke hisab se naam.
  String get countLabel {
    final n = filtered.length;
    final text = query.value;
    if (text.isNotEmpty) return l10n.resultsForQuery(n, lnum(n), text);
    switch (selectedFilter.value) {
      case 1:
        return l10n.trendingDishesCount(n, lnum(n));
      case 2:
        return l10n.restaurantsCount(n, lnum(n));
      default:
        return l10n.resultsCount(n, lnum(n));
    }
  }

  /// Filter lagne ke baad jo list dikhni hai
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
          // filter sheet: minimum rating (0 = Any)
          return r.rating >= f.minRating;
        })
        .toList();

    // sort: 0 = Best match (API ka order), 1 = Top rated
    if (f.sort == 1) list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  @override
  void onInit() {
    super.onInit();
    search();
  }

  /// Text field mein likhte hi (thori der ruk kar) search
  void onQueryChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), search);
  }

  void selectFilter(int index) => selectedFilter.value = index;

  void applyFilters(SearchFilters filters) => appliedFilters.value = filters;

  /// Query ho to search API, khali ho to popular restaurants (Explore ke "See all" se).
  Future<void> search() async {
    _debounce?.cancel();
    final seq = ++_searchSeq;
    final text = queryController.text.trim();
    query.value = text;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      if (text.isEmpty) {
        // Explore ke "See all": restaurants aur trending dishes, pehla page
        _restaurantPage = 1;
        await Future.wait([
          _restaurants.loadRestaurants(limit: _pageLimit),
          _dishes.loadTrendingDishes(),
        ]);
        if (seq != _searchSeq) return;
        _hasMoreRestaurants = _restaurants.restaurants.length >= _pageLimit;
        _hasMoreDishes = _dishes.hasMoreTrending.value;
        results.assignAll(_emptyQueryResults());
      } else {
        await _search.search(value: text, type: 'all');
        if (seq != _searchSeq) return;
        errorMessage.value = _search.errorMessage.value;
        results.assignAll([
          ..._search.restaurants.map(SearchResult.fromSearchRestaurant),
          ..._search.dishes.map(SearchResult.fromSearchDish),
        ]);
      }
    } finally {
      if (seq == _searchSeq) isLoading.value = false;
    }
  }

  /// Khali query par dikhne wali list: restaurants + trending dishes
  List<SearchResult> _emptyQueryResults() => [
    ..._restaurants.restaurants.map(SearchResult.fromListItem),
    ..._dishes.trendingDishes.map(SearchResult.fromTrendingDish),
  ];

  /// List ke end par agla page (sirf khali query par; text search API mein
  /// page / limit hai hi nahi). Selected chip ke hisab se restaurants / dishes.
  Future<void> loadMore() async {
    if (query.value.isNotEmpty || isLoading.value || isLoadingMore.value) {
      return;
    }
    final wantRestaurants = selectedFilter.value != 1 && _hasMoreRestaurants;
    final wantDishes = selectedFilter.value != 2 && _hasMoreDishes;
    if (!wantRestaurants && !wantDishes) return;

    isLoadingMore.value = true;
    try {
      await Future.wait([
        if (wantRestaurants) _loadMoreRestaurants(),
        if (wantDishes) _loadMoreDishes(),
      ]);
      results.assignAll(_emptyQueryResults());
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> _loadMoreRestaurants() async {
    final next = _restaurantPage + 1;
    final before = _restaurants.restaurants.length;
    await _restaurants.loadRestaurants(page: next, limit: _pageLimit);
    final added = _restaurants.restaurants.length - before;
    if (added > 0) _restaurantPage = next;
    _hasMoreRestaurants = added >= _pageLimit;
  }

  Future<void> _loadMoreDishes() async {
    await _dishes.loadTrendingDishes(loadMore: true);
    _hasMoreDishes = _dishes.hasMoreTrending.value;
  }

  void clearQuery() {
    queryController.clear();
    // khali text par popular restaurants wapas
    search();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    queryController.dispose();
    super.onClose();
  }
}
