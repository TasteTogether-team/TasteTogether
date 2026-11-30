
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/feedapimodels/homefeed_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/homefeed_service.dart';

class HomeFeedViewModel extends GetxController {
  final HomeFeedService homeFeedService = HomeFeedService();

  final RxList<HomeFeedReviewModel> reviews =
      <HomeFeedReviewModel>[].obs;

  final RxString selectedTab = 'community'.obs;
  final RxInt currentPage = 1.obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;

  final RxString errorMessage = ''.obs;

  static const int pageLimit = 20;

  @override
  void onInit() {
    super.onInit();
    fetchHomeFeed();
  }

  Future<void> fetchHomeFeed({String? tab}) async {
    if (tab != null) {
      selectedTab.value = tab;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      currentPage.value = 1;
      hasMore.value = true;

      final response = await homeFeedService.getHomeFeed(
        tab: selectedTab.value,
        page: currentPage.value,
        limit: pageLimit,
      );

      reviews.assignAll(response.reviews);
      hasMore.value = response.reviews.length >= response.limit;
    } on ApiException catch (e) {
      reviews.clear();
      errorMessage.value = e.message;
    } catch (_) {
      reviews.clear();
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeTab(String tab) async {
    if (selectedTab.value == tab) return;

    await fetchHomeFeed(tab: tab);
  }

  Future<void> loadMoreFeed() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) {
      return;
    }

    try {
      isLoadingMore.value = true;

      final nextPage = currentPage.value + 1;

      final response = await homeFeedService.getHomeFeed(
        tab: selectedTab.value,
        page: nextPage,
        limit: pageLimit,
      );

      if (response.reviews.isNotEmpty) {
        reviews.addAll(response.reviews);
        currentPage.value = nextPage;
      }

      hasMore.value = response.reviews.length >= response.limit;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load more reviews.';
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshFeed() async {
    await fetchHomeFeed();
  }
}
