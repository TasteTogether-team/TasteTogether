
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:tastetogether/models/main_application/savedapimodel/saved_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/restaurant_service.dart';
import 'package:tastetogether/services/api_services/dish_service.dart';
import 'package:tastetogether/services/api_services/saved_service.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';

class SavedViewModel extends GetxController {
  static const List<String> filters = [
    'All',
    'Restaurants',
    'Dishes',
  ];

  final RxInt selectedFilter = 0.obs;

  // Saved items received from the Saved API.
  final RxList<SavedItemModel> places = <SavedItemModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;

  final SavedService _savedService = SavedService();
  final RestaurantService _restaurantService = RestaurantService();
  final DishService _dishService = DishService();

  int currentPage = 1;
  final int limit = 20;

  /// Returns the list according to the selected UI filter.
  List<SavedItemModel> get visible {
    switch (selectedFilter.value) {
      case 1:
        return places
            .where((item) => item.type == 'restaurant')
            .toList();

      case 2:
        return places
            .where((item) => item.type == 'dish')
            .toList();

      default:
        return places.toList();
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchSaved();
  }

  /// Select All, Restaurants, or Dishes filter.
  void selectFilter(int index) {
    if (index < 0 || index >= filters.length) return;
    selectedFilter.value = index;
  }

  /// Fetch saved restaurants and dishes.
  Future<void> fetchSaved() async {
    if (isLoading.value) return;

    isLoading.value = true;
    currentPage = 1;
    hasMore.value = true;

    try {
      final response = await _savedService.getSaved(
        type: 'all',
        page: currentPage,
        limit: limit,
      );

      places.assignAll(response.items);
      _syncStore(response.items);
      hasMore.value = response.items.length >= response.limit;
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError(
        'Server ka jawab samajh nahi aaya. Dobara try karein.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Load the next page of saved items.
  Future<void> loadMoreSaved() async {
    if (isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value) {
      return;
    }

    isLoadingMore.value = true;

    try {
      final nextPage = currentPage + 1;

      final response = await _savedService.getSaved(
        type: 'all',
        page: nextPage,
        limit: limit,
      );

      if (response.items.isNotEmpty) {
        places.addAll(response.items);
        _syncStore(response.items);
        currentPage = nextPage;
      }

      hasMore.value = response.items.length >= response.limit;
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError(
        'Server ka jawab samajh nahi aaya. Dobara try karein.',
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Remove a saved restaurant or dish from the server and list.
  Future<void> remove(SavedItemModel item) async {
    try {
      if (item.type == 'restaurant') {
        final restaurant = item.restaurant;

        if (restaurant == null) return;

        await _restaurantService.unsaveRestaurant(restaurant.id);
      } else if (item.type == 'dish') {
        final dish = item.dish;

        if (dish == null) return;

        await _dishService.unsaveDish(dish.id);
      } else {
        return;
      }

      places.remove(item);
      if (item.type == 'restaurant' && item.restaurant != null) {
        SavedStateStore.to.setRestaurant(item.restaurant!.id, false);
      } else if (item.type == 'dish' && item.dish != null) {
        SavedStateStore.to.setDish(item.dish!.id, false);
      }
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError(
        'Server ka jawab samajh nahi aaya. Dobara try karein.',
      );
    }
  }

  /// Refresh saved items.
  // Saved list mein jo hai wo saved hi hai: baqi screens ka bookmark sync.
  void _syncStore(List<SavedItemModel> items) {
    for (final item in items) {
      if (item.type == 'restaurant' && item.restaurant != null) {
        SavedStateStore.to.setRestaurant(item.restaurant!.id, true);
      } else if (item.type == 'dish' && item.dish != null) {
        SavedStateStore.to.setDish(item.dish!.id, true);
      }
    }
  }

  Future<void> refreshSaved() async {
    await fetchSaved();
  }

  void _showError(String message) {
    AppSnack.error(message, title: 'Oops');
  }
}
