import 'package:get/get.dart';

import 'package:tastetogether/models/main_application/resturantapimodels/resturant_list_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_details_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_reviews_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_dishes_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_save_model.dart';

import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/restaurant_service.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';

class RestaurantViewModel extends GetxController {
  final RestaurantService restaurantService = RestaurantService();

  final RxList<RestaurantListItem> restaurants = <RestaurantListItem>[].obs;

  final Rxn<RestaurantDetailsModel> restaurantDetails =
      Rxn<RestaurantDetailsModel>();

  final RxList<RestaurantReviewModel> restaurantReviews =
      <RestaurantReviewModel>[].obs;

  final RxList<RestaurantDishModel> restaurantDishes =
      <RestaurantDishModel>[].obs;

  final Rxn<RestaurantSaveModel> saveResponse = Rxn<RestaurantSaveModel>();

  RxMap<String, bool> get savedStates => SavedStateStore.to.restaurants;

  final RxSet<String> savingRestaurantIds = <String>{}.obs;

  final restaurantsPage = 1.obs;
  final restaurantsLimit = 20.obs;

  final reviewsPage = 1.obs;
  final reviewsLimit = 20.obs;

  final dishesPage = 1.obs;
  final dishesLimit = 20.obs;

  final isRestaurantsLoading = false.obs;
  final isDetailsLoading = false.obs;
  final isReviewsLoading = false.obs;
  final isDishesLoading = false.obs;

  Future<void> loadRestaurants({
    String? cuisine,
    String? sort,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 20,
  }) async {
    await runWithLoading(isRestaurantsLoading, () async {
      final response = await restaurantService.getRestaurants(
        cuisine: cuisine,
        sort: sort,
        lat: lat,
        lng: lng,
        page: page,
        limit: limit,
      );

      if (page == 1) {
        restaurants.assignAll(response.restaurants);
      } else {
        for (final restaurant in response.restaurants) {
          final alreadyExists = restaurants.any(
            (item) => item.id == restaurant.id,
          );

          if (!alreadyExists) {
            restaurants.add(restaurant);
          }
        }
      }

      restaurantsPage.value = response.page;
      restaurantsLimit.value = response.limit;

      for (final restaurant in response.restaurants) {
        savedStates[restaurant.id] = restaurant.isSaved;
      }
    });
  }

  Future<void> loadRestaurantDetails(String restaurantId) async {
    await runWithLoading(isDetailsLoading, () async {
      final response = await restaurantService.getRestaurantById(restaurantId);

      restaurantDetails.value = response;
      savedStates[response.id] = response.isSaved;
    });
  }

  Future<void> loadRestaurantReviews({
    required String restaurantId,
    int page = 1,
    int limit = 20,
  }) async {
    await runWithLoading(isReviewsLoading, () async {
      final response = await restaurantService.getRestaurantReviews(
        restaurantId,
        page: page,
        limit: limit,
      );

      if (page == 1) {
        restaurantReviews.assignAll(response.reviews);
      } else {
        for (final review in response.reviews) {
          final alreadyExists = restaurantReviews.any(
            (item) => item.id == review.id,
          );

          if (!alreadyExists) {
            restaurantReviews.add(review);
          }
        }
      }

      reviewsPage.value = response.page;
      reviewsLimit.value = response.limit;
    });
  }

  Future<void> loadRestaurantDishes({
    required String restaurantId,
    int page = 1,
    int limit = 20,
  }) async {
    await runWithLoading(isDishesLoading, () async {
      final response = await restaurantService.getRestaurantDishes(
        restaurantId,
        page: page,
        limit: limit,
      );

      if (page == 1) {
        restaurantDishes.assignAll(response.dishes);
      } else {
        for (final dish in response.dishes) {
          final alreadyExists = restaurantDishes.any(
            (item) => item.id == dish.id,
          );

          if (!alreadyExists) {
            restaurantDishes.add(dish);
          }
        }
      }

      dishesPage.value = response.page;
      dishesLimit.value = response.limit;
    });
  }

  Future<void> saveRestaurant(String restaurantId) async {
    if (restaurantId.isEmpty || savingRestaurantIds.contains(restaurantId)) {
      return;
    }

    savingRestaurantIds.add(restaurantId);

    try {
      final response = await restaurantService.saveRestaurant(restaurantId);

      saveResponse.value = response;
      savedStates[restaurantId] = response.isSaved;
    } on ApiException catch (error) {
      showError(error.message);
    } on FormatException {
      showError('Invalid server response. Please try again.');
    } catch (_) {
      showError('Something went wrong. Please try again.');
    } finally {
      savingRestaurantIds.remove(restaurantId);
    }
  }

  Future<void> unsaveRestaurant(String restaurantId) async {
    if (restaurantId.isEmpty || savingRestaurantIds.contains(restaurantId)) {
      return;
    }

    savingRestaurantIds.add(restaurantId);

    try {
      final response = await restaurantService.unsaveRestaurant(restaurantId);

      saveResponse.value = response;
      savedStates[restaurantId] = response.isSaved;
    } on ApiException catch (error) {
      showError(error.message);
    } on FormatException {
      showError('Invalid server response. Please try again.');
    } catch (_) {
      showError('Something went wrong. Please try again.');
    } finally {
      savingRestaurantIds.remove(restaurantId);
    }
  }

  Future<void> toggleSaveRestaurant(
    String restaurantId, {
    required bool defaultValue,
  }) async {
    if (restaurantId.isEmpty || savingRestaurantIds.contains(restaurantId)) {
      return;
    }

    final currentlySaved = savedStates[restaurantId] ?? defaultValue;

    if (currentlySaved) {
      await unsaveRestaurant(restaurantId);
    } else {
      await saveRestaurant(restaurantId);
    }
  }

  bool isRestaurantSaved(String restaurantId, bool defaultValue) {
    return savedStates[restaurantId] ?? defaultValue;
  }

  bool isRestaurantSaving(String restaurantId) {
    return savingRestaurantIds.contains(restaurantId);
  }

  Future<void> runWithLoading(RxBool loading, Future<void> Function() operation) async {
    if (loading.value) return;

    loading.value = true;

    try {
      await operation();
    } on ApiException catch (error) {
      showError(error.message);
    } on FormatException {
      showError('Invalid server response. Please try again.');
    } catch (_) {
      showError('Something went wrong. Please try again.');
    } finally {
      loading.value = false;
    }
  }

  void showError(String message) {
    Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);
  }

  void clearRestaurants() {
    restaurants.clear();
    restaurantsPage.value = 1;
    restaurantsLimit.value = 20;
  }

  void clearRestaurantDetails() {
    restaurantDetails.value = null;
  }

  void clearRestaurantReviews() {
    restaurantReviews.clear();
    reviewsPage.value = 1;
    reviewsLimit.value = 20;
  }

  void clearRestaurantDishes() {
    restaurantDishes.clear();
    dishesPage.value = 1;
    dishesLimit.value = 20;
  }

  void clearSaveResponse() {
    saveResponse.value = null;
  }
}
