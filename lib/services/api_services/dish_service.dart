
import 'package:tastetogether/models/main_application/dishesapimodels/dish_details_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_reviews_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/dish_save_model.dart';
import 'package:tastetogether/models/main_application/dishesapimodels/trending_dishes_model.dart';
import 'package:tastetogether/services/api/api_client.dart';
import 'package:tastetogether/services/api/api_endpoints.dart';

class DishService {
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

  Future<DishDetailsModel> getDishById(String dishId) async {
    final response = await ApiClient.get(
      ApiEndpoints.dishById(dishId),
    );

    return DishDetailsModel.fromJson(response);
  }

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

  Future<DishSaveModel> saveDish(String dishId) async {
    final response = await ApiClient.post(
      ApiEndpoints.saveDish(dishId),
    );

    return DishSaveModel.fromJson(response);
  }

  Future<DishSaveModel> unsaveDish(String dishId) async {
    final response = await ApiClient.delete(
      ApiEndpoints.saveDish(dishId),
    );

    return DishSaveModel.fromJson(response);
  }
}
