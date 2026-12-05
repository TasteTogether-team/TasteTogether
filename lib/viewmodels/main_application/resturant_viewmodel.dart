import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';

import 'package:tastetogether/models/main_application/resturantapimodels/resturant_list_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_details_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_reviews_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_dishes_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_save_model.dart';

import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/restaurant_service.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';

class RestaurantViewModel extends GetxController {
  // API service
  final RestaurantService restaurantService = RestaurantService();

  // Restaurant list
  final RxList<RestaurantListItem> restaurants = <RestaurantListItem>[].obs;

  // Selected restaurant details
  final Rxn<RestaurantDetailsModel> restaurantDetails =
      Rxn<RestaurantDetailsModel>();

  // Restaurant reviews
  final RxList<RestaurantReviewModel> restaurantReviews =
      <RestaurantReviewModel>[].obs;

  // Paginated restaurant dishes
  final RxList<RestaurantDishModel> restaurantDishes =
      <RestaurantDishModel>[].obs;

  // Save and unsave API response
  final Rxn<RestaurantSaveModel> saveResponse = Rxn<RestaurantSaveModel>();

  // Latest saved state for each restaurant
  // Shared store: Restaurant / Dish / Saved screens ek hi state dekhti hain.
  RxMap<String, bool> get savedStates => SavedStateStore.to.restaurants;

  // Restaurant IDs with an ongoing save or unsave request prevent from dublication 
  final RxSet<String> savingRestaurantIds = <String>{}.obs;

  // Restaurant list pagination
  final restaurantsPage = 1.obs;
  final restaurantsLimit = 20.obs;

  // Restaurant reviews pagination
  final reviewsPage = 1.obs;
  final reviewsLimit = 20.obs;

  // Restaurant dishes pagination
  final dishesPage = 1.obs;
  final dishesLimit = 20.obs;

  // Loading states
  final isRestaurantsLoading = false.obs;
  final isDetailsLoading = false.obs;
  final isReviewsLoading = false.obs;
  final isDishesLoading = false.obs;

  // Fetch paginated restaurants with optional filters
  Future<void> loadRestaurants({
    String? cuisine,
    String? sort,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 20,
  }) async {
    await _run(isRestaurantsLoading, () async {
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

  // Fetch details of a specific restaurant
  Future<void> loadRestaurantDetails(String restaurantId) async {
    await _run(isDetailsLoading, () async {
      final response = await restaurantService.getRestaurantById(restaurantId);

      restaurantDetails.value = response;
      savedStates[response.id] = response.isSaved;
    });
  }

  // Fetch paginated reviews of a restaurant
  Future<void> loadRestaurantReviews({
    required String restaurantId,
    int page = 1,
    int limit = 20,
  }) async {
    await _run(isReviewsLoading, () async {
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

  // Fetch paginated dishes of a restaurant
  Future<void> loadRestaurantDishes({
    required String restaurantId,
    int page = 1,
    int limit = 20,
  }) async {
    await _run(isDishesLoading, () async {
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

  // Save a restaurant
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

  // Unsave a restaurant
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

  // Toggle saved state using the latest known value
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

  // Get the latest saved state of a restaurant
  bool isRestaurantSaved(String restaurantId, bool defaultValue) {
    return savedStates[restaurantId] ?? defaultValue;
  }

  // Check whether a restaurant save request is in progress
  bool isRestaurantSaving(String restaurantId) {
    return savingRestaurantIds.contains(restaurantId);
  }

  // Execute an API operation with common loading and error handling
  Future<void> _run(RxBool loading, Future<void> Function() operation) async {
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

  // Show error message
  void showError(String message) {
    AppSnack.error(message);
  }

  // Clear restaurant list and pagination
  void clearRestaurants() {
    restaurants.clear();
    restaurantsPage.value = 1;
    restaurantsLimit.value = 20;
  }

  // Clear selected restaurant details
  void clearRestaurantDetails() {
    restaurantDetails.value = null;
  }

  // Clear restaurant reviews and pagination
  void clearRestaurantReviews() {
    restaurantReviews.clear();
    reviewsPage.value = 1;
    reviewsLimit.value = 20;
  }

  // Clear restaurant dishes and pagination
  void clearRestaurantDishes() {
    restaurantDishes.clear();
    dishesPage.value = 1;
    dishesLimit.value = 20;
  }

  // Clear save response
  void clearSaveResponse() {
    saveResponse.value = null;
  }
}
