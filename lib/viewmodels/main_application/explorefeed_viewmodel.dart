
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/feedapimodels/explorefeed_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/explorefeed_service.dart';

class ExploreFeedViewModel extends GetxController {
  final ExploreFeedService exploreFeedService = ExploreFeedService();

  final RxList<String> categories = <String>[].obs;

  final RxList<ExploreRestaurantModel> popularRestaurants =
      <ExploreRestaurantModel>[].obs;

  final RxList<ExploreDishModel> trendingDishes =
      <ExploreDishModel>[].obs;

  final RxList<ExploreRestaurantModel> nearby =
      <ExploreRestaurantModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchExploreFeed();
  }

  Future<void> fetchExploreFeed() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await exploreFeedService.getExploreFeed();

      categories.assignAll(response.categories);
      popularRestaurants.assignAll(response.popularRestaurants);
      trendingDishes.assignAll(response.trendingDishes);
      nearby.assignAll(response.nearby);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshExploreFeed() async {
    await fetchExploreFeed();
  }
}
