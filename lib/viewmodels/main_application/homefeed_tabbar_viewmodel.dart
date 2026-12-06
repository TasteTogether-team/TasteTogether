// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:tastetogether/models/main_application/post_models.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/dish_service.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/services/api_services/saved_service.dart';
import 'package:tastetogether/services/fcm/fcm_sender.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_viewmodel.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';
import 'package:tastetogether/viewmodels/user_activity/saved_viewmodel.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Home feed screen ka controller: tabs, Community chips aur like / save (dish).
/// Posts API wale HomeFeedViewModel se aati hain (har tab ka apna).
class TabbarViewModel extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final TabController tabController;

  final RxInt currentTab = 0.obs;

  final RxList<Post> followingPosts = <Post>[].obs;
  final RxList<Post> communityPosts = <Post>[].obs;

  /// True jab tak feed load ho rahi hai.
  final RxBool isLoading = false.obs;

  /// True jab agla page load ho raha hai.
  final RxBool isLoadingMore = false.obs;

  final ReviewService _reviewService = ReviewService();
  final DishService _dishService = DishService();
  final SavedService _savedService = SavedService();

  /// Jin posts ki like request chal rahi hai (double tap se do requests na jayen)
  final Set<String> _likeInFlight = {};

  /// Jin dishes ki save request chal rahi hai
  final Set<String> _saveInFlight = {};

  // Registered controllers nahi, har tab ka apna API helper
  final HomeFeedViewModel _following = HomeFeedViewModel();
  final HomeFeedViewModel _community = HomeFeedViewModel();

  /// Community tab ke upar ki chips. Ek waqt mein ek select, shuru mein Trending.
  /// (Nearby / Top rated hata diye: unka data API se nahi aata.)
  static List<String> get communityFilters => [l10n.trending, l10n.newLabel];

  final RxInt communityFilter = 0.obs;

  /// API ka original order (newest pehle).
  final List<String> communityOrder = [];

  @override
  void onInit() {
    super.onInit();

    tabController = TabController(length: 2, vsync: this);

    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        currentTab.value = tabController.index;
      }
    });

    // Load feeds from API when screen opens.
    refreshFeeds();
  }

  /// Switch between Following and Community tabs.
  void goToTab(int index) {
    tabController.animateTo(index);
  }

  /// Select Community filter.
  void selectCommunityFilter(int index) {
    communityFilter.value = index;
    sortCommunity();
  }

  /// Sort Community posts according to selected filter.
  void sortCommunity() {
    final list = communityPosts.toList();

    int byApiOrder(Post a, Post b) =>
        communityOrder.indexOf(a.id).compareTo(communityOrder.indexOf(b.id));

    if (communityFilter.value == 0) {
      // Trending: likes + comments zyada wali posts pehle (barabar ho to API order)
      list.sort((a, b) {
        final c = (b.likes + b.comments).compareTo(a.likes + a.comments);
        return c != 0 ? c : byApiOrder(a, b);
      });
    } else {
      // New: asli date se sab se nayi pehle (date na ho to API order)
      list.sort((a, b) {
        final da = a.createdAt;
        final db = b.createdAt;
        if (da != null && db != null) {
          final c = db.compareTo(da);
          if (c != 0) return c;
        }
        return byApiOrder(a, b);
      });
    }

    communityPosts.assignAll(list);
  }

  /// Like / Unlike post (review) API se.
  /// Pehle screen foran badalti hai, API fail ho to wapas pehle jaisi.
  Future<void> toggleLike(String id) async {
    if (_likeInFlight.contains(id)) return;

    final current = [
      ...followingPosts,
      ...communityPosts,
    ].firstWhereOrNull((p) => p.id == id);
    if (current == null) return;

    final wasLiked = current.isLiked;
    final oldLikes = current.likes;
    _likeInFlight.add(id);

    updatePost(
      id,
      (p) => p.copyWith(
        isLiked: !wasLiked,
        likes: wasLiked ? oldLikes - 1 : oldLikes + 1,
      ),
    );

    try {
      final result = wasLiked
          ? await _reviewService.unlikeReview(id)
          : await _reviewService.likeReview(id);

      // server ka asli count
      updatePost(
        id,
        (p) => p.copyWith(isLiked: result.liked, likes: result.likeCount),
      );

      // Push: post ke malik ko (sirf like par, unlike par nahi)
      if (!wasLiked && result.liked) {
        FcmSender.notifyLike(toUserId: current.userId, dishName: current.dishName);
      }
    } catch (e) {
      // API fail: pehle wali halat
      updatePost(id, (p) => p.copyWith(isLiked: wasLiked, likes: oldLikes));
      AppSnack.error(
        e is ApiException ? e.message : l10n.couldNotUpdateLike,
        title: l10n.oops,
      );
    } finally {
      _likeInFlight.remove(id);
      // Trending ka order likes badalne par dobara
      if (communityFilter.value == 0) {
        sortCommunity();
      }
    }
  }

  /// Post ka bookmark: us post ki dish Save / Unsave hoti hai (API: dish save).
  /// Review ko alag save karne ki API nahi hai, isliye dish save hoti hai
  /// (Saved tab mein dishes mein aati hai). State SavedStateStore mein hoti hai,
  /// is liye Dish / Saved screens mein bhi wahi nazar aati hai.
  Future<void> toggleSave(String id) async {
    final post = [
      ...followingPosts,
      ...communityPosts,
    ].firstWhereOrNull((p) => p.id == id);
    final dishId = post?.dishId ?? '';
    if (post == null) return;
    if (dishId.isEmpty) {
      AppSnack.info(l10n.noDishToSave, title: l10n.save);
      return;
    }
    if (_saveInFlight.contains(dishId)) return;

    final store = SavedStateStore.to;
    final wasSaved = store.dishState(dishId) ?? false;
    _saveInFlight.add(dishId);

    // pehle screen foran badalti hai, API fail ho to wapas
    store.setDish(dishId, !wasSaved);
    try {
      final result = wasSaved
          ? await _dishService.unsaveDish(dishId)
          : await _dishService.saveDish(dishId);
      store.setDish(dishId, result.isSaved);

      // Saved tab ki list bhi taaza ho (warna nayi dish wahan nazar nahi aati)
      if (Get.isRegistered<SavedViewModel>()) {
        Get.find<SavedViewModel>().fetchSaved();
      }

      // Push: post ke malik ko (sirf save par, unsave par nahi)
      if (!wasSaved && result.isSaved) {
        FcmSender.notifySave(toUserId: post.userId, dishName: post.dishName);
      }
    } catch (e) {
      store.setDish(dishId, wasSaved);
      AppSnack.error(
        e is ApiException ? e.message : l10n.couldNotUpdateSavedDishes,
        title: l10n.oops,
      );
    } finally {
      _saveInFlight.remove(dishId);
    }
  }

  /// GET /api/saved?type=dish ke saare pages se SavedStateStore bharta hai,
  /// taake 20 se zyada saved dishes hon tab bhi Home ke bookmark sahi dikhein.
  /// Jo dish store mein saved thi lekin ab server ki list mein nahi (doosre phone
  /// se unsave hui), uska bookmark khali kar deta hai.
  Future<void> _syncSavedDishes() async {
    try {
      final savedIds = <String>{};
      var complete = false;
      var page = 1;
      while (page <= 50) {
        final response = await _savedService.getSaved(
          type: 'dish',
          page: page,
          limit: 50,
        );
        for (final item in response.items) {
          final dish = item.dish;
          if (item.type == 'dish' && dish != null) {
            savedIds.add(dish.id);
            SavedStateStore.to.setDish(dish.id, true);
          }
        }
        if (response.items.length < response.limit) {
          complete = true;
          break;
        }
        page++;
      }

      // poori list mili ho tabhi purani saved state hatao
      if (complete) {
        final store = SavedStateStore.to;
        final stale = store.dishes.entries
            .where(
              (e) =>
                  e.value &&
                  !savedIds.contains(e.key) &&
                  !_saveInFlight.contains(e.key),
            )
            .map((e) => e.key)
            .toList();
        for (final id in stale) {
          store.setDish(id, false);
        }
      }
    } catch (_) {
      // bookmark sirf default (khali) rahega, feed par asar nahi
    }
  }

  /// Comments screen se aaya asli count (feed ke card par bhi wahi dikhe)
  void setCommentCount(String id, int count) {
    updatePost(id, (p) => p.copyWith(comments: count));
    // Trending ka order comments badalne par bhi badal sakta hai
    if (communityFilter.value == 0) sortCommunity();
  }

  /// Update post in both lists.
  /// Same post can exist in Following and Community.
  ///
  /// Named updatePost to avoid conflict with GetxController.update().
  void updatePost(String id, Post Function(Post) change) {
    for (final list in [followingPosts, communityPosts]) {
      final index = list.indexWhere((p) => p.id == id);

      if (index != -1) {
        list[index] = change(list[index]);
      }
    }
  }

  /// Pull to refresh.
  /// Fetches both Following and Community feeds from API.
  /// If one tab fails, the other can still display its data.
  Future<void> refreshFeeds() async {
    isLoading.value = true;

    try {
      await Future.wait([
        _following.fetchHomeFeed(tab: 'following'),
        _community.fetchHomeFeed(tab: 'community'),
      ]);

      // Update Following feed if API succeeds.
      if (_following.errorMessage.value.isEmpty) {
        followingPosts.assignAll(_following.reviews.map(Post.fromHomeFeed));
      }

      // Update Community feed if API succeeds.
      if (_community.errorMessage.value.isEmpty) {
        communityPosts.assignAll(_community.reviews.map(Post.fromHomeFeed));

        communityOrder
          ..clear()
          ..addAll(communityPosts.map((p) => p.id));

        sortCommunity();
      }

      // Home feed API dish ki saved state nahi bhejti: saved dishes ka poora
      // list (saare pages) laa kar bookmark sahi karo. Feed ko rokta nahi.
      _syncSavedDishes();

      final error = _following.errorMessage.value.isNotEmpty
          ? _following.errorMessage.value
          : _community.errorMessage.value;
      if (error.isNotEmpty) {
        AppSnack.error(error, title: l10n.oops);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// List ke end par agla page (tab: 0 = Following, 1 = Community).
  /// Pehle se maujood posts ki like / save state nahi badalti.
  Future<void> loadMore(int tab) async {
    final api = tab == 0 ? _following : _community;
    final posts = tab == 0 ? followingPosts : communityPosts;
    if (isLoading.value || isLoadingMore.value || !api.hasMore.value) return;

    isLoadingMore.value = true;
    try {
      await api.loadMoreFeed();
      final known = posts.map((p) => p.id).toSet();
      final fresh = api.reviews
          .map(Post.fromHomeFeed)
          .where((p) => !known.contains(p.id))
          .toList();
      posts.addAll(fresh);
      if (tab == 1) {
        communityOrder.addAll(fresh.map((p) => p.id));
        sortCommunity();
      }
    } finally {
      isLoadingMore.value = false;
    }
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }
}