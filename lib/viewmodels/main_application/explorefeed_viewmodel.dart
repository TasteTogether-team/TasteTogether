
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/feedapimodels/explorefeed_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/explorefeed_service.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';


class ExploreFeedViewModel extends GetxController {
  final ExploreFeedService _exploreFeedService = ExploreFeedService();

  // Explore feed data
  final RxList<String> categories = <String>[].obs;

  final RxList<ExploreRestaurantModel> popularRestaurants =
      <ExploreRestaurantModel>[].obs;

  final RxList<ExploreDishModel> trendingDishes =
      <ExploreDishModel>[].obs;

  final RxList<ExploreRestaurantModel> nearby =
      <ExploreRestaurantModel>[].obs;

  // Loading and error state
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchExploreFeed();
  }

  // Fetch explore feed
  Future<void> fetchExploreFeed() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _exploreFeedService.getExploreFeed();

      categories.assignAll(response.categories);
      popularRestaurants.assignAll(response.popularRestaurants);
      trendingDishes.assignAll(response.trendingDishes);
      nearby.assignAll(response.nearby);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = l10n.somethingWentWrong;
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh explore feed
  Future<void> refreshExploreFeed() async {
    await fetchExploreFeed();
  }
}
