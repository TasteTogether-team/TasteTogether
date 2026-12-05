
import 'package:tastetogether/models/main_application/dishesapimodels/dish_details_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_reviews_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_save_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/trending_dishes_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class DishService {
  // Get trending dishes with pagination.
  Future<TrendingDishesResponse> getTrendingDishes({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.trendingDishes,
      query: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );

    return TrendingDishesResponse.fromJson(response);
  }

  // Get dish details by ID.
  Future<DishDetailsModel> getDishById(String dishId) async {
    final response = await ApiClient.get(
      ApiEndpoints.dishById(dishId),
    );

    return DishDetailsModel.fromJson(response);
  }

  // Get dish reviews with pagination.
  Future<DishReviewsResponse> getDishReviews(
    String dishId, {
    int page = 1,
    int limit = 20,
  }) async {
    final response = await ApiClient.get(
      ApiEndpoints.dishReviews(dishId),
      query: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );

    return DishReviewsResponse.fromJson(response);
  }

  // Save a dish.
  Future<DishSaveModel> saveDish(String dishId) async {
    final response = await ApiClient.post(
      ApiEndpoints.saveDish(dishId),
    );

    return DishSaveModel.fromJson(response);
  }

  // Remove a dish from saved items.
  Future<DishSaveModel> unsaveDish(String dishId) async {
    final response = await ApiClient.delete(
      ApiEndpoints.saveDish(dishId),
    );

    return DishSaveModel.fromJson(response);
  }
}
