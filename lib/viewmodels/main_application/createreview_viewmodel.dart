import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_dishes_model.dart';
import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/search_service.dart';
import 'package:tastetogether/services/api_services/restaurant_service.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';

class CreateReviewViewModel extends GetxController {
  CreateReviewViewModel({
    this.restaurantId,
    this.dishId,
    String? restaurantName,
    String? dishName,
  }) {
    restaurantController.text = restaurantName ?? '';
    dishController.text = dishName ?? '';
  }

  static const int maxReviewLength = 500;
  static const int maxPhotos = 3;
  static const int dishesPageSize = 20;

  final String? restaurantId;
  final String? dishId;

  final SearchService searchService = SearchService();
  final RestaurantService restaurantService = RestaurantService();
  final ReviewService reviewService = ReviewService();
  final ImagePicker imagePicker = ImagePicker();

  final restaurantController = TextEditingController();
  final dishController = TextEditingController();
  final reviewController = TextEditingController();

  final RxList<SearchRestaurantModel> restaurantResults =
      <SearchRestaurantModel>[].obs;

  final RxList<RestaurantDishModel> dishes = <RestaurantDishModel>[].obs;

  final RxnString selectedRestaurantId = RxnString();
  final RxnString selectedDishId = RxnString();

  final RxInt rating = 0.obs;
  final RxString reviewText = ''.obs;

  final RxList<XFile> photos = <XFile>[].obs;

  final RxBool isSearchingRestaurants = false.obs;
  final RxBool isLoadingDishes = false.obs;
  final RxBool isLoadingMoreDishes = false.obs;
  final RxBool isSubmitting = false.obs;

  final RxString restaurantQuery = ''.obs;

  final RxString searchError = ''.obs;
  final RxString dishError = ''.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<ReviewModel> createdReview = Rxn<ReviewModel>();

  Timer? searchDebounce;
  int searchRequestId = 0;

  int dishesPage = 1;
  bool hasMoreDishes = false;

  String get ratingLabel {
    switch (rating.value) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very good';
      case 5:
        return 'Excellent';
      default:
        return 'Select a rating';
    }
  }

  bool get canSubmit =>
      selectedRestaurantId.value != null &&
      selectedDishId.value != null &&
      rating.value > 0 &&
      reviewText.value.trim().isNotEmpty &&
      !isSubmitting.value;

  @override
  void onInit() {
    super.onInit();

    reviewController.addListener(() {
      reviewText.value = reviewController.text;
    });

    if (restaurantId != null && restaurantId!.isNotEmpty) {
      selectedRestaurantId.value = restaurantId;
      loadDishes(restaurantId!);
    }

    if (dishId != null && dishId!.isNotEmpty) {
      selectedDishId.value = dishId;
    }
  }

  void resetRestaurantSearch() {
    searchDebounce?.cancel();
    searchRequestId++;
    restaurantResults.clear();
    restaurantQuery.value = '';
    searchError.value = '';
    isSearchingRestaurants.value = false;
  }

  Future<void> searchRestaurants(String query) async {
    searchDebounce?.cancel();

    final requestId = ++searchRequestId;
    final searchQuery = query.trim();

    restaurantQuery.value = searchQuery;

    if (searchQuery.isEmpty) {
      restaurantResults.clear();
      searchError.value = '';
      isSearchingRestaurants.value = false;
      return;
    }

    isSearchingRestaurants.value = true;
    searchError.value = '';

    searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () async {
        try {
          final response = await searchService.search(
            query: searchQuery,
            type: 'all',
          );

          if (requestId != searchRequestId) return;

          restaurantResults.assignAll(response.restaurants);
        } on ApiException catch (e) {
          if (requestId != searchRequestId) return;

          restaurantResults.clear();
          searchError.value = e.message;
        } catch (_) {
          if (requestId != searchRequestId) return;

          restaurantResults.clear();
          searchError.value = 'Unable to search restaurants.';
        } finally {
          if (requestId == searchRequestId) {
            isSearchingRestaurants.value = false;
          }
        }
      },
    );
  }

  Future<void> selectRestaurant(SearchRestaurantModel restaurant) async {
    selectedRestaurantId.value = restaurant.id;
    restaurantController.text = restaurant.name;

    selectedDishId.value = null;
    dishController.clear();

    dishes.clear();
    dishError.value = '';

    await loadDishes(restaurant.id);
  }

  Future<void> loadDishes(String id) async {
    try {
      isLoadingDishes.value = true;
      dishError.value = '';
      dishes.clear();
      dishesPage = 1;
      hasMoreDishes = false;

      final response = await restaurantService.getRestaurantDishes(
        id,
        page: 1,
        limit: dishesPageSize,
      );

      if (selectedRestaurantId.value != id) return;

      dishes.assignAll(response.dishes);
      hasMoreDishes = response.dishes.length >= dishesPageSize;

      if (dishId != null && dishId!.isNotEmpty) {
        final matchingDish = dishes.firstWhereOrNull(
          (dish) => dish.id == dishId,
        );

        if (matchingDish != null) {
          selectDish(matchingDish);
        }
      }
    } on ApiException catch (e) {
      if (selectedRestaurantId.value == id) {
        dishError.value = e.message;
      }
    } catch (_) {
      if (selectedRestaurantId.value == id) {
        dishError.value = 'Unable to load restaurant dishes.';
      }
    } finally {
      if (selectedRestaurantId.value == id) {
        isLoadingDishes.value = false;
      }
    }
  }

  Future<void> loadMoreDishes() async {
    final id = selectedRestaurantId.value;

    if (id == null ||
        !hasMoreDishes ||
        isLoadingDishes.value ||
        isLoadingMoreDishes.value) {
      return;
    }

    try {
      isLoadingMoreDishes.value = true;

      final response = await restaurantService.getRestaurantDishes(
        id,
        page: dishesPage + 1,
        limit: dishesPageSize,
      );

      if (selectedRestaurantId.value != id) return;

      dishesPage += 1;
      hasMoreDishes = response.dishes.length >= dishesPageSize;

      final existingIds = dishes.map((dish) => dish.id).toSet();
      dishes.addAll(
        response.dishes.where((dish) => !existingIds.contains(dish.id)),
      );
    } catch (_) {
      Get.snackbar('Dishes', 'Could not load more dishes.');
    } finally {
      isLoadingMoreDishes.value = false;
    }
  }

  void selectDish(RestaurantDishModel dish) {
    if (dish.restaurantId.isNotEmpty &&
        dish.restaurantId != selectedRestaurantId.value) {
      dishError.value = 'Select a dish from the selected restaurant.';
      return;
    }

    selectedDishId.value = dish.id;
    dishController.text = dish.name;
    dishError.value = '';
  }

  void setRating(int value) {
    rating.value = value;
  }

  Future<void> addPhoto() async {
    if (photos.length >= maxPhotos) return;

    try {
      final photo = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (photo != null) {
        photos.add(photo);
      }
    } catch (_) {
      Get.snackbar('Photo', 'Unable to select photo.');
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < photos.length) {
      photos.removeAt(index);
    }
  }

  void refreshMyProfile() {
    if (!Get.isRegistered<UserViewModel>()) return;
    final user = Get.find<UserViewModel>();
    final id = user.currentUser.value?.id ?? '';
    user.loadProfile();
    if (id.isNotEmpty) user.loadUserReviews(otherUserId: id);
  }

  Future<void> publishReview() async {
    if (!canSubmit) return;

    final restaurant = selectedRestaurantId.value!;
    final dish = selectedDishId.value!;

    try {
      isSubmitting.value = true;
      errorMessage.value = '';

      final result = await reviewService.createReview(
        restaurantId: restaurant,
        dishId: dish,
        rating: rating.value,
        text: reviewText.value.trim(),

        photoUrl: null,
      );

      createdReview.value = result;
      refreshMyProfile();

      Get.back(result: result);

      Get.snackbar(
        'Review published',
        'Your review has been published successfully.',
      );
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      Get.snackbar('Unable to publish review', e.message);
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      Get.snackbar('Error', errorMessage.value);
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    searchDebounce?.cancel();

    restaurantController.dispose();
    dishController.dispose();
    reviewController.dispose();

    super.onClose();
  }
}
