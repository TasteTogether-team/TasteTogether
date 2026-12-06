import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/search_service.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class SearchViewModel extends GetxController {
  final SearchService _searchService = SearchService();

  // Search state
  final RxString query = ''.obs;
  final RxString selectedType = 'all'.obs;
  final RxString selectedSort = 'best_match'.obs;

  // Search results
  final RxList<SearchRestaurantModel> restaurants =
      <SearchRestaurantModel>[].obs;

  final RxList<SearchDishModel> dishes = <SearchDishModel>[].obs;

  // Loading and error state
  final RxBool isLoading = false.obs;
  final RxBool hasSearched = false.obs;
  final RxString errorMessage = ''.obs;

  // Perform search API request
  Future<void> search({
    String? value,
    String? type,
    String? sort,
  }) async {
    if (value != null) {
      query.value = value;
    }

    if (type != null) {
      selectedType.value = type;
    }

    if (sort != null) {
      selectedSort.value = sort;
    }

    final searchQuery = query.value.trim();

    if (searchQuery.isEmpty) {
      restaurants.clear();
      dishes.clear();
      hasSearched.value = false;
      errorMessage.value = '';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _searchService.search(
        query: searchQuery,
        type: selectedType.value,
        sort: selectedSort.value,
      );

      restaurants.assignAll(response.restaurants);
      dishes.assignAll(response.dishes);

      hasSearched.value = true;
    } on ApiException catch (e) {
      restaurants.clear();
      dishes.clear();
      errorMessage.value = e.message;
      hasSearched.value = true;
    } catch (e) {
      restaurants.clear();
      dishes.clear();
      errorMessage.value = l10n.somethingWentWrong;
      hasSearched.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  // Clear search results and reset search state
  void clearSearch() {
    query.value = '';
    restaurants.clear();
    dishes.clear();
    errorMessage.value = '';
    hasSearched.value = false;
  }
}