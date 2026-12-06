import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tastetogether/models/main_application/searchapimodel/search_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_dishes_model.dart';
import 'package:tastetogether/models/main_application/reviewapimodels/review_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/search_service.dart';
import 'package:tastetogether/services/api_services/restaurant_service.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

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
  static const int _dishesPageSize = 20;

  final String? restaurantId;
  final String? dishId;

  final SearchService _searchService = SearchService();
  final RestaurantService _restaurantService = RestaurantService();
  final ReviewService _reviewService = ReviewService();
  final ImagePicker _imagePicker = ImagePicker();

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

  // Restaurant picker mein jo text type hua (empty / no result mein farq ke liye)
  final RxString restaurantQuery = ''.obs;

  final RxString searchError = ''.obs;
  final RxString dishError = ''.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<ReviewModel> createdReview = Rxn<ReviewModel>();

  Timer? _searchDebounce;
  int _searchRequestId = 0;

  int _dishesPage = 1;
  bool _hasMoreDishes = false;

  String get ratingLabel {
    switch (rating.value) {
      case 1:
        return l10n.ratingPoor;
      case 2:
        return l10n.ratingFair;
      case 3:
        return l10n.ratingGood;
      case 4:
        return l10n.ratingVeryGood;
      case 5:
        return l10n.ratingExcellent;
      default:
        return l10n.selectARating;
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

  /// Picker dobara khulne par purani search saaf karne ke liye.
  void resetRestaurantSearch() {
    _searchDebounce?.cancel();
    _searchRequestId++;
    restaurantResults.clear();
    restaurantQuery.value = '';
    searchError.value = '';
    isSearchingRestaurants.value = false;
  }

  Future<void> searchRestaurants(String query) async {
    _searchDebounce?.cancel();

    final requestId = ++_searchRequestId;
    final searchQuery = query.trim();

    restaurantQuery.value = searchQuery;

    if (searchQuery.isEmpty) {
      restaurantResults.clear();
      searchError.value = '';
      isSearchingRestaurants.value = false;
      return;
    }

    // Typing ke dauran loader dikhao, result aane se pehle purani list nahi.
    isSearchingRestaurants.value = true;
    searchError.value = '';

    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final response = await _searchService.search(
          query: searchQuery,
          type: 'all',
        );

        if (requestId != _searchRequestId) return;

        restaurantResults.assignAll(response.restaurants);

        debugPrint(
          '[CreateReview] search "$searchQuery": '
          '${response.restaurants.length} restaurants',
        );
      } on ApiException catch (e) {
        if (requestId != _searchRequestId) return;

        debugPrint('[CreateReview] search error: ${e.message}');
        restaurantResults.clear();
        searchError.value = e.message;
      } catch (e) {
        if (requestId != _searchRequestId) return;

        debugPrint('[CreateReview] search error: $e');
        restaurantResults.clear();
        searchError.value = l10n.unableToSearchRestaurants;
      } finally {
        if (requestId == _searchRequestId) {
          isSearchingRestaurants.value = false;
        }
      }
    });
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
      _dishesPage = 1;
      _hasMoreDishes = false;

      final response = await _restaurantService.getRestaurantDishes(
        id,
        page: 1,
        limit: _dishesPageSize,
      );

      if (selectedRestaurantId.value != id) return;

      // Endpoint khud is restaurant ki dishes deta hai, is liye yahan dobara
      // restaurantId se filter nahi karte (response mein id na ho to list
      // khali ho jati thi).
      dishes.assignAll(response.dishes);
      _hasMoreDishes = response.dishes.length >= _dishesPageSize;

      debugPrint('[CreateReview] dishes for $id: ${response.dishes.length}');

      if (dishId != null && dishId!.isNotEmpty) {
        final matchingDish = dishes.firstWhereOrNull(
          (dish) => dish.id == dishId,
        );

        if (matchingDish != null) {
          selectDish(matchingDish);
        }
      }
    } on ApiException catch (e) {
      debugPrint('[CreateReview] dishes error: ${e.message}');
      if (selectedRestaurantId.value == id) {
        dishError.value = e.message;
      }
    } catch (e) {
      debugPrint('[CreateReview] dishes error: $e');
      if (selectedRestaurantId.value == id) {
        dishError.value = l10n.unableToLoadDishes;
      }
    } finally {
      if (selectedRestaurantId.value == id) {
        isLoadingDishes.value = false;
      }
    }
  }

  /// Dish list ke end par pahunchne par agla page.
  Future<void> loadMoreDishes() async {
    final id = selectedRestaurantId.value;

    if (id == null ||
        !_hasMoreDishes ||
        isLoadingDishes.value ||
        isLoadingMoreDishes.value) {
      return;
    }

    try {
      isLoadingMoreDishes.value = true;

      final response = await _restaurantService.getRestaurantDishes(
        id,
        page: _dishesPage + 1,
        limit: _dishesPageSize,
      );

      if (selectedRestaurantId.value != id) return;

      _dishesPage += 1;
      _hasMoreDishes = response.dishes.length >= _dishesPageSize;

      final existingIds = dishes.map((dish) => dish.id).toSet();
      dishes.addAll(
        response.dishes.where((dish) => !existingIds.contains(dish.id)),
      );
    } catch (e) {
      debugPrint('[CreateReview] more dishes error: $e');
    } finally {
      isLoadingMoreDishes.value = false;
    }
  }

  void selectDish(RestaurantDishModel dish) {
    // Sirf tab reject karo jab dish par ID maujood ho aur dusre restaurant ki ho.
    if (dish.restaurantId.isNotEmpty &&
        dish.restaurantId != selectedRestaurantId.value) {
      dishError.value = l10n.selectDishFromRestaurant;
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
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (photo != null) {
        photos.add(photo);
      }
    } catch (_) {
      AppSnack.error(
        l10n.unableToSelectPhoto,
        title: l10n.photo,
        position: SnackPosition.TOP,
      );
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < photos.length) {
      photos.removeAt(index);
    }
  }

  /// Publish ke baad Profile ka "My reviews" grid aur review count bhi naya ho
  void _refreshMyProfile() {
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

      final result = await _reviewService.createReview(
        restaurantId: restaurant,
        dishId: dish,
        rating: rating.value,
        text: reviewText.value.trim(),
        // TODO: photo upload pending, backend mein upload endpoint nahi.
        // Endpoint aane par photos[] upload karke yahan URL bhejna hai.
        photoUrl: null,
      );

      createdReview.value = result;
      _refreshMyProfile();

      Get.back(result: result);

      AppSnack.success(
        l10n.reviewPublishedSuccess,
        title: l10n.reviewPublished,
        position: SnackPosition.TOP,
      );
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      AppSnack.error(
        e.message,
        title: l10n.unableToPublishReview,
        position: SnackPosition.TOP,
      );
    } catch (_) {
      errorMessage.value = l10n.somethingWentWrong;
      AppSnack.error(errorMessage.value, position: SnackPosition.TOP);
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();

    restaurantController.dispose();
    dishController.dispose();
    reviewController.dispose();

    super.onClose();
  }
}
