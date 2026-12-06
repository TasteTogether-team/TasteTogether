
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/feedapimodels/homefeed_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/homefeed_service.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';


class HomeFeedViewModel extends GetxController {
  final HomeFeedService _homeFeedService = HomeFeedService();

  // Feed state
   RxList<HomeFeedReviewModel> reviews =
      <HomeFeedReviewModel>[].obs;

  final RxString selectedTab = 'community'.obs;
  final RxInt currentPage = 1.obs;

  // Loading and pagination state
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

  // Fetch home feed
  Future<void> fetchHomeFeed({String? tab}) async {
    if (tab != null) {
      selectedTab.value = tab;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      currentPage.value = 1;
      hasMore.value = true;

      final response = await _homeFeedService.getHomeFeed(
        tab: selectedTab.value,
        page: currentPage.value,
        limit: pageLimit,
      );

      reviews.assignAll(response.reviews);
            reviews(response.reviews);

      hasMore.value = response.reviews.length >= response.limit;
    } on ApiException catch (e) {
      reviews.clear();
      errorMessage.value = e.message;
    } catch (e) {
      reviews.clear();
      errorMessage.value = l10n.somethingWentWrong;
    } finally {
      isLoading.value = false;
    }
  }

  // Change feed tab
  Future<void> changeTab(String tab) async {
    if (selectedTab.value == tab) return;

    await fetchHomeFeed(tab: tab);
  }

  // Load next page
  Future<void> loadMoreFeed() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) {
      return;
    }

    try {
      isLoadingMore.value = true;

      final nextPage = currentPage.value + 1;

      final response = await _homeFeedService.getHomeFeed(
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
    } catch (e) {
      errorMessage.value = l10n.unableToLoadMoreReviews;
    } finally {
      isLoadingMore.value = false;
    }
  }

  // Refresh feed
  Future<void> refreshFeed() async {
    await fetchHomeFeed();
  }
}
