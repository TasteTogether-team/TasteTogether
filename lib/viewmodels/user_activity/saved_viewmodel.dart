
import 'package:get/get.dart';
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

  final RxList<SavedItemModel> places = <SavedItemModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxString errorMessage = ''.obs;

  final SavedService savedService = SavedService();
  final RestaurantService restaurantService = RestaurantService();
  final DishService dishService = DishService();

  int currentPage = 1;
  final int limit = 20;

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

  void selectFilter(int index) {
    if (index < 0 || index >= filters.length) return;
    selectedFilter.value = index;
  }

  Future<void> fetchSaved() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';
    currentPage = 1;
    hasMore.value = true;

    try {
      final response = await savedService.getSaved(
        type: 'all',
        page: currentPage,
        limit: limit,
      );

      places.assignAll(response.items);
      syncSavedStore(response.items);
      hasMore.value = response.items.length >= response.limit;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      showError(e.message);
    } catch (_) {
      errorMessage.value = 'Invalid server response. Please try again.';
      showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreSaved() async {
    if (isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value) {
      return;
    }

    isLoadingMore.value = true;

    try {
      final nextPage = currentPage + 1;

      final response = await savedService.getSaved(
        type: 'all',
        page: nextPage,
        limit: limit,
      );

      if (response.items.isNotEmpty) {
        places.addAll(response.items);
        syncSavedStore(response.items);
        currentPage = nextPage;
      }

      hasMore.value = response.items.length >= response.limit;
    } on ApiException catch (e) {
      showError(e.message);
    } catch (_) {
      showError(
        'Invalid server response. Please try again.',
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> remove(SavedItemModel item) async {
    try {
      if (item.type == 'restaurant') {
        final restaurant = item.restaurant;

        if (restaurant == null) return;

        await restaurantService.unsaveRestaurant(restaurant.id);
      } else if (item.type == 'dish') {
        final dish = item.dish;

        if (dish == null) return;

        await dishService.unsaveDish(dish.id);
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
      showError(e.message);
    } catch (_) {
      showError(
        'Invalid server response. Please try again.',
      );
    }
  }

  void syncSavedStore(List<SavedItemModel> items) {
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

  void showError(String message) {
    Get.snackbar(
      'Oops',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
