
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_details_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_reviews_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_save_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/trending_dishes_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/dish_service.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class DishViewModel extends GetxController {
  final DishService _dishService = DishService();

  SavedStateStore get _savedStateStore => SavedStateStore.to;

  // Trending dishes.
  final RxList<TrendingDishModel> trendingDishes =
      <TrendingDishModel>[].obs;

  final RxBool isLoadingTrending = false.obs;
  final RxString trendingErrorMessage = ''.obs;

  // Dish details.
  final Rxn<DishDetailsModel> dishDetails =
      Rxn<DishDetailsModel>();

  final RxBool isLoadingDetails = false.obs;
  final RxString detailsErrorMessage = ''.obs;

  // Dish reviews.
  final RxList<DishReviewModel> dishReviews =
      <DishReviewModel>[].obs;

  final RxBool isLoadingReviews = false.obs;
  final RxString reviewsErrorMessage = ''.obs;

  // Save response.
  final Rxn<DishSaveModel> saveResponse =
      Rxn<DishSaveModel>();

  final RxString saveErrorMessage = ''.obs;

  // Track individual dish save requests.
  final RxSet<String> savingDishIds = <String>{}.obs;

  // Trending pagination.
  int trendingPage = 1;
  final int trendingLimit = 20;

  final RxBool hasMoreTrending = true.obs;

  // Reviews pagination.
  int reviewsPage = 1;
  final int reviewsLimit = 20;

  final RxBool hasMoreReviews = true.obs;

  String? _currentReviewsDishId;

  // Fetch trending dishes.
  Future<void> loadTrendingDishes({
    bool loadMore = false,
  }) async {
    if (isLoadingTrending.value) return;
    if (loadMore && !hasMoreTrending.value) return;

    isLoadingTrending.value = true;
    trendingErrorMessage.value = '';

    try {
      final nextPage = loadMore ? trendingPage + 1 : 1;

      final response = await _dishService.getTrendingDishes(
        page: nextPage,
        limit: trendingLimit,
      );

      if (loadMore) {
        final existingIds =
            trendingDishes.map((dish) => dish.id).toSet();

        for (final dish in response.dishes) {
          if (existingIds.add(dish.id)) {
            trendingDishes.add(dish);
          }
        }
      } else {
        trendingDishes.assignAll(response.dishes);
      }

      trendingPage = response.page;

      for (final dish in response.dishes) {
        _savedStateStore.setDish(dish.id, dish.isSaved);
      }

      hasMoreTrending.value =
          response.dishes.length >= response.limit;
    } catch (e) {
      _handleError(e, trendingErrorMessage);
    } finally {
      isLoadingTrending.value = false;
    }
  }

  // Refresh trending dishes.
  Future<void> refreshTrendingDishes() async {
    if (isLoadingTrending.value) return;

    trendingPage = 1;
    hasMoreTrending.value = true;

    await loadTrendingDishes();
  }

  // Fetch dish details.
  Future<void> loadDishDetails(String dishId) async {
    if (isLoadingDetails.value || dishId.isEmpty) return;

    isLoadingDetails.value = true;
    detailsErrorMessage.value = '';

    try {
      final response = await _dishService.getDishById(dishId);

      dishDetails.value = response;
      _savedStateStore.setDish(dishId, response.isSaved);
    } catch (e) {
      _handleError(e, detailsErrorMessage);
    } finally {
      isLoadingDetails.value = false;
    }
  }

  // Fetch dish reviews.
  Future<void> loadDishReviews(
    String dishId, {
    bool loadMore = false,
  }) async {
    if (isLoadingReviews.value || dishId.isEmpty) return;
    if (loadMore && !hasMoreReviews.value) return;

    // Reset pagination when switching to another dish.
    if (_currentReviewsDishId != dishId) {
      if (loadMore) return;

      _currentReviewsDishId = dishId;
      reviewsPage = 1;
      hasMoreReviews.value = true;
      dishReviews.clear();
    }

    isLoadingReviews.value = true;
    reviewsErrorMessage.value = '';

    try {
      final nextPage = loadMore ? reviewsPage + 1 : 1;

      final response = await _dishService.getDishReviews(
        dishId,
        page: nextPage,
        limit: reviewsLimit,
      );

      if (loadMore) {
        final existingIds =
            dishReviews.map((review) => review.id).toSet();

        for (final review in response.reviews) {
          if (existingIds.add(review.id)) {
            dishReviews.add(review);
          }
        }
      } else {
        dishReviews.assignAll(response.reviews);
      }

      reviewsPage = response.page;

      hasMoreReviews.value =
          response.reviews.length >= response.limit;
    } catch (e) {
      _handleError(e, reviewsErrorMessage);
    } finally {
      isLoadingReviews.value = false;
    }
  }

  // Refresh dish reviews.
  Future<void> refreshDishReviews(String dishId) async {
    if (isLoadingReviews.value || dishId.isEmpty) return;

    _currentReviewsDishId = dishId;
    reviewsPage = 1;
    hasMoreReviews.value = true;

    await loadDishReviews(dishId);
  }

  // Save a dish.
  Future<void> saveDish(String dishId) async {
    if (dishId.isEmpty || savingDishIds.contains(dishId)) return;

    savingDishIds.add(dishId);
    saveErrorMessage.value = '';

    try {
      final response = await _dishService.saveDish(dishId);

      saveResponse.value = response;
      _savedStateStore.setDish(dishId, response.isSaved);
    } catch (e) {
      _handleError(e, saveErrorMessage);
      AppSnack.error(saveErrorMessage.value);
    } finally {
      savingDishIds.remove(dishId);
    }
  }

  // Unsave a dish.
  Future<void> unsaveDish(String dishId) async {
    if (dishId.isEmpty || savingDishIds.contains(dishId)) return;

    savingDishIds.add(dishId);
    saveErrorMessage.value = '';

    try {
      final response = await _dishService.unsaveDish(dishId);

      saveResponse.value = response;
      _savedStateStore.setDish(dishId, response.isSaved);
    } catch (e) {
      _handleError(e, saveErrorMessage);
      AppSnack.error(saveErrorMessage.value);
    } finally {
      savingDishIds.remove(dishId);
    }
  }

  // Toggle dish saved state.
  Future<void> toggleSaveDish(String dishId) async {
    if (dishId.isEmpty || savingDishIds.contains(dishId)) return;

    if (isDishSaved(dishId)) {
      await unsaveDish(dishId);
    } else {
      await saveDish(dishId);
    }
  }

  // Get current saved state.
  bool isDishSaved(String dishId) {
    final savedState = _savedStateStore.dishState(dishId);

    if (savedState != null) return savedState;

    if (dishDetails.value?.id == dishId) {
      return dishDetails.value!.isSaved;
    }

    for (final dish in trendingDishes) {
      if (dish.id == dishId) {
        return dish.isSaved;
      }
    }

    return false;
  }

  // Check whether a dish is being saved or unsaved.
  bool isDishSaving(String dishId) {
    return savingDishIds.contains(dishId);
  }

  // Reset trending pagination.
  void resetTrendingPagination() {
    trendingPage = 1;
    hasMoreTrending.value = true;
  }

  // Reset reviews pagination.
  void resetReviewsPagination() {
    reviewsPage = 1;
    hasMoreReviews.value = true;
    _currentReviewsDishId = null;
  }

  // Clear dish details.
  void clearDishDetails() {
    dishDetails.value = null;
    detailsErrorMessage.value = '';
  }

  // Clear dish reviews.
  void clearDishReviews() {
    dishReviews.clear();
    reviewsErrorMessage.value = '';
    resetReviewsPagination();
  }

  // Clear all dish data.
  void clearAllDishData() {
    trendingDishes.clear();
    dishDetails.value = null;
    dishReviews.clear();
    saveResponse.value = null;

    trendingPage = 1;
    reviewsPage = 1;

    hasMoreTrending.value = true;
    hasMoreReviews.value = true;

    _currentReviewsDishId = null;

    trendingErrorMessage.value = '';
    detailsErrorMessage.value = '';
    reviewsErrorMessage.value = '';
    saveErrorMessage.value = '';

    // Shared saved states are cleared separately during logout.
  }

  // Handle API errors.
  void _handleError(
    dynamic error,
    RxString errorState,
  ) {
    if (error is ApiException) {
      errorState.value = error.message;
    } else {
      errorState.value =
          l10n.somethingWentWrong;
    }
  }
}
