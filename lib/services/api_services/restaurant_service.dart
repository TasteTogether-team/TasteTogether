import 'package:tastetogether/models/main_application/resturantapimodels/resturant_list_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_details_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_reviews_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_dishes_model.dart';
import 'package:tastetogether/models/main_application/resturantapimodels/resturant_save_model.dart';

import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class RestaurantService {
  Future<RestaurantListResponse> getRestaurants({
    String? cuisine,
    String? sort,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 20,
  }) async {
    final Map<String, String> query = {
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (cuisine != null) query['cuisine'] = cuisine;
    if (sort != null) query['sort'] = sort;
    if (lat != null) query['lat'] = lat.toString();
    if (lng != null) query['lng'] = lng.toString();

    final response = await ApiClient.get(
      ApiEndpoints.restaurants,
      query: query,
    );

    return RestaurantListResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<RestaurantDetailsModel> getRestaurantById(String restaurantId) async {
    final response = await ApiClient.get(
      ApiEndpoints.restaurantById(restaurantId),
    );

    return RestaurantDetailsModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<RestaurantReviewsResponse> getRestaurantReviews(
    String restaurantId, {
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.restaurantReviews(restaurantId),
      query: {'page': page.toString(), 'limit': limit.toString()},
    );

    return RestaurantReviewsResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<RestaurantDishesResponse> getRestaurantDishes(
    String restaurantId, {
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.restaurantDishes(restaurantId),
      query: {'page': page.toString(), 'limit': limit.toString()},
    );

    return RestaurantDishesResponse.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<RestaurantSaveModel> saveRestaurant(String restaurantId) async {
    final response = await ApiClient.post(
      ApiEndpoints.saveRestaurant(restaurantId),
    );

    return RestaurantSaveModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<RestaurantSaveModel> unsaveRestaurant(String restaurantId) async {
    final response = await ApiClient.delete(
      ApiEndpoints.saveRestaurant(restaurantId),
    );

    return RestaurantSaveModel.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }
}
