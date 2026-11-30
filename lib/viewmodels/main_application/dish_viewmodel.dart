
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_details_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_reviews_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_save_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/trending_dishes_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/dish_service.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';

class DishViewModel extends GetxController {
  final DishService dishService = DishService();

  SavedStateStore get savedStateStore => SavedStateStore.to;

  final RxList<TrendingDishModel> trendingDishes =
      <TrendingDishModel>[].obs;

  final RxBool isLoadingTrending = false.obs;
  final RxString trendingErrorMessage = ''.obs;

  final Rxn<DishDetailsModel> dishDetails =
      Rxn<DishDetailsModel>();

  final RxBool isLoadingDetails = false.obs;
  final RxString detailsErrorMessage = ''.obs;

  final RxList<DishReviewModel> dishReviews =
      <DishReviewModel>[].obs;

  final RxBool isLoadingReviews = false.obs;
  final RxString reviewsErrorMessage = ''.obs;

  final Rxn<DishSaveModel> saveResponse =
      Rxn<DishSaveModel>();

  final RxString saveErrorMessage = ''.obs;

  final RxSet<String> savingDishIds = <String>{}.obs;

  int trendingPage = 1;
  final int trendingLimit = 20;

  final RxBool hasMoreTrending = true.obs;

  int reviewsPage = 1;
  final int reviewsLimit = 20;

  final RxBool hasMoreReviews = true.obs;

  String? currentReviewsDishId;

  Future<void> loadTrendingDishes({
    bool loadMore = false,
  }) async {
    if (isLoadingTrending.value) return;
    if (loadMore && !hasMoreTrending.value) return;

    isLoadingTrending.value = true;
    trendingErrorMessage.value = '';

    try {
      final nextPage = loadMore ? trendingPage + 1 : 1;

      final response = await dishService.getTrendingDishes(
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
        savedStateStore.setDish(dish.id, dish.isSaved);
      }

      hasMoreTrending.value =
          response.dishes.length >= response.limit;
    } catch (e) {
      handleError(e, trendingErrorMessage);
    } finally {
      isLoadingTrending.value = false;
    }
  }

  Future<void> refreshTrendingDishes() async {
    if (isLoadingTrending.value) return;

    trendingPage = 1;
    hasMoreTrending.value = true;

    await loadTrendingDishes();
  }

  Future<void> loadDishDetails(String dishId) async {
    if (isLoadingDetails.value || dishId.isEmpty) return;

    isLoadingDetails.value = true;
    detailsErrorMessage.value = '';

    try {
      final response = await dishService.getDishById(dishId);

      dishDetails.value = response;
      savedStateStore.setDish(dishId, response.isSaved);
    } catch (e) {
      handleError(e, detailsErrorMessage);
    } finally {
      isLoadingDetails.value = false;
    }
  }

  Future<void> loadDishReviews(
    String dishId, {
    bool loadMore = false,
  }) async {
    if (isLoadingReviews.value || dishId.isEmpty) return;
    if (loadMore && !hasMoreReviews.value) return;

    if (currentReviewsDishId != dishId) {
      if (loadMore) return;

      currentReviewsDishId = dishId;
      reviewsPage = 1;
      hasMoreReviews.value = true;
      dishReviews.clear();
    }

    isLoadingReviews.value = true;
    reviewsErrorMessage.value = '';

    try {
      final nextPage = loadMore ? reviewsPage + 1 : 1;

      final response = await dishService.getDishReviews(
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
      handleError(e, reviewsErrorMessage);
    } finally {
      isLoadingReviews.value = false;
    }
  }

  Future<void> refreshDishReviews(String dishId) async {
    if (isLoadingReviews.value || dishId.isEmpty) return;

    currentReviewsDishId = dishId;
    reviewsPage = 1;
    hasMoreReviews.value = true;

    await loadDishReviews(dishId);
  }

  Future<void> saveDish(String dishId) async {
    if (dishId.isEmpty || savingDishIds.contains(dishId)) return;

    savingDishIds.add(dishId);
    saveErrorMessage.value = '';

    try {
      final response = await dishService.saveDish(dishId);

      saveResponse.value = response;
      savedStateStore.setDish(dishId, response.isSaved);
    } catch (e) {
      handleError(e, saveErrorMessage);
      Get.snackbar(
        'Error',
        saveErrorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      savingDishIds.remove(dishId);
    }
  }

  Future<void> unsaveDish(String dishId) async {
    if (dishId.isEmpty || savingDishIds.contains(dishId)) return;

    savingDishIds.add(dishId);
    saveErrorMessage.value = '';

    try {
      final response = await dishService.unsaveDish(dishId);

      saveResponse.value = response;
      savedStateStore.setDish(dishId, response.isSaved);
    } catch (e) {
      handleError(e, saveErrorMessage);
      Get.snackbar(
        'Error',
        saveErrorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      savingDishIds.remove(dishId);
    }
  }

  Future<void> toggleSaveDish(String dishId) async {
    if (dishId.isEmpty || savingDishIds.contains(dishId)) return;

    if (isDishSaved(dishId)) {
      await unsaveDish(dishId);
    } else {
      await saveDish(dishId);
    }
  }

  bool isDishSaved(String dishId) {
    final savedState = savedStateStore.dishState(dishId);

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

  bool isDishSaving(String dishId) {
    return savingDishIds.contains(dishId);
  }

  void resetTrendingPagination() {
    trendingPage = 1;
    hasMoreTrending.value = true;
  }

  void resetReviewsPagination() {
    reviewsPage = 1;
    hasMoreReviews.value = true;
    currentReviewsDishId = null;
  }

  void clearDishDetails() {
    dishDetails.value = null;
    detailsErrorMessage.value = '';
  }

  void clearDishReviews() {
    dishReviews.clear();
    reviewsErrorMessage.value = '';
    resetReviewsPagination();
  }

  void clearAllDishData() {
    trendingDishes.clear();
    dishDetails.value = null;
    dishReviews.clear();
    saveResponse.value = null;

    trendingPage = 1;
    reviewsPage = 1;

    hasMoreTrending.value = true;
    hasMoreReviews.value = true;

    currentReviewsDishId = null;

    trendingErrorMessage.value = '';
    detailsErrorMessage.value = '';
    reviewsErrorMessage.value = '';
    saveErrorMessage.value = '';
  }

  void handleError(
    dynamic error,
    RxString errorState,
  ) {
    if (error is ApiException) {
      errorState.value = error.message;
    } else {
      errorState.value =
          'Something went wrong. Please try again.';
    }
  }
}
