// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/post_models.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/dish_service.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/services/api_services/saved_service.dart';
import 'package:tastetogether/services/FCM/fcm_sender.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_viewmodel.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';
import 'package:tastetogether/viewmodels/user_activity/saved_viewmodel.dart';

class TabbarViewModel extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final TabController tabController;

  final RxInt currentTab = 0.obs;

  final RxList<Post> followingPosts = <Post>[].obs;
  final RxList<Post> communityPosts = <Post>[].obs;

  final RxBool isLoading = false.obs;

  final RxBool isLoadingMore = false.obs;

  final RxString followingError = ''.obs;
  final RxString communityError = ''.obs;

  final ReviewService reviewService = ReviewService();
  final DishService dishService = DishService();
  final SavedService savedService = SavedService();

  final Set<String> likeInFlight = {};

  final Set<String> saveInFlight = {};

  final HomeFeedViewModel followingFeed = HomeFeedViewModel();
  final HomeFeedViewModel communityFeed = HomeFeedViewModel();

  static const List<String> communityFilters = ['Trending', 'New'];

  final RxInt communityFilter = 0.obs;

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

    refreshFeeds();
  }

  void goToTab(int index) {
    tabController.animateTo(index);
  }

  void selectCommunityFilter(int index) {
    communityFilter.value = index;
    sortCommunity();
  }

  void sortCommunity() {
    final list = communityPosts.toList();

    int byApiOrder(Post a, Post b) =>
        communityOrder.indexOf(a.id).compareTo(communityOrder.indexOf(b.id));

    if (communityFilter.value == 0) {
      list.sort((a, b) {
        final c = (b.likes + b.comments).compareTo(a.likes + a.comments);
        return c != 0 ? c : byApiOrder(a, b);
      });
    } else {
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

  Future<void> toggleLike(String id) async {
    if (likeInFlight.contains(id)) return;

    final current = [
      ...followingPosts,
      ...communityPosts,
    ].firstWhereOrNull((p) => p.id == id);
    if (current == null) return;

    final wasLiked = current.isLiked;
    final oldLikes = current.likes;
    likeInFlight.add(id);

    updatePost(
      id,
      (p) => p.copyWith(
        isLiked: !wasLiked,
        likes: wasLiked ? oldLikes - 1 : oldLikes + 1,
      ),
    );

    try {
      final result = wasLiked
          ? await reviewService.unlikeReview(id)
          : await reviewService.likeReview(id);

      updatePost(
        id,
        (p) => p.copyWith(isLiked: result.liked, likes: result.likeCount),
      );

      if (!wasLiked && result.liked) {
        FcmSender.notifyLike(toUserId: current.userId, dishName: current.dishName);
      }
    } catch (e) {
      updatePost(id, (p) => p.copyWith(isLiked: wasLiked, likes: oldLikes));
      Get.snackbar(
        'Oops',
        e is ApiException ? e.message : 'Could not update your like.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      likeInFlight.remove(id);

      if (communityFilter.value == 0) {
        sortCommunity();
      }
    }
  }

  Future<void> toggleSave(String id) async {
    final post = [
      ...followingPosts,
      ...communityPosts,
    ].firstWhereOrNull((p) => p.id == id);
    final dishId = post?.dishId ?? '';
    if (post == null) return;
    if (dishId.isEmpty) {
      Get.snackbar(
        'Save',
        'This post has no dish to save.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (saveInFlight.contains(dishId)) return;

    final store = SavedStateStore.to;
    final wasSaved = store.dishState(dishId) ?? false;
    saveInFlight.add(dishId);

    store.setDish(dishId, !wasSaved);
    try {
      final result = wasSaved
          ? await dishService.unsaveDish(dishId)
          : await dishService.saveDish(dishId);
      store.setDish(dishId, result.isSaved);

      if (Get.isRegistered<SavedViewModel>()) {
        Get.find<SavedViewModel>().fetchSaved();
      }

      if (!wasSaved && result.isSaved) {
        FcmSender.notifySave(toUserId: post.userId, dishName: post.dishName);
      }
    } catch (e) {
      store.setDish(dishId, wasSaved);
      Get.snackbar(
        'Oops',
        e is ApiException ? e.message : 'Could not update your saved dishes.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      saveInFlight.remove(dishId);
    }
  }

  Future<void> syncSavedDishes() async {
    try {
      final savedIds = <String>{};
      var complete = false;
      var page = 1;
      while (page <= 50) {
        final response = await savedService.getSaved(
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

      if (complete) {
        final store = SavedStateStore.to;
        final stale = store.dishes.entries
            .where(
              (e) =>
                  e.value &&
                  !savedIds.contains(e.key) &&
                  !saveInFlight.contains(e.key),
            )
            .map((e) => e.key)
            .toList();
        for (final id in stale) {
          store.setDish(id, false);
        }
      }
    } catch (_) {
    }
  }

  void setCommentCount(String id, int count) {
    updatePost(id, (p) => p.copyWith(comments: count));

    if (communityFilter.value == 0) sortCommunity();
  }

  void updatePost(String id, Post Function(Post) change) {
    for (final list in [followingPosts, communityPosts]) {
      final index = list.indexWhere((p) => p.id == id);

      if (index != -1) {
        list[index] = change(list[index]);
      }
    }
  }

  Future<void> refreshFeeds() async {
    isLoading.value = true;
    followingError.value = '';
    communityError.value = '';

    try {
      await Future.wait([
        followingFeed.fetchHomeFeed(tab: 'following'),
        communityFeed.fetchHomeFeed(tab: 'community'),
      ]);

      if (followingFeed.errorMessage.value.isEmpty) {
        followingPosts.assignAll(followingFeed.reviews.map(Post.fromHomeFeed));
      } else {
        followingError.value = followingFeed.errorMessage.value;
      }

      if (communityFeed.errorMessage.value.isEmpty) {
        communityPosts.assignAll(communityFeed.reviews.map(Post.fromHomeFeed));

        communityOrder
          ..clear()
          ..addAll(communityPosts.map((p) => p.id));

        sortCommunity();
      } else {
        communityError.value = communityFeed.errorMessage.value;
      }

      syncSavedDishes();

      final error = followingFeed.errorMessage.value.isNotEmpty
          ? followingFeed.errorMessage.value
          : communityFeed.errorMessage.value;
      if (error.isNotEmpty) {
        Get.snackbar('Oops', error, snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore(int tab) async {
    final api = tab == 0 ? followingFeed : communityFeed;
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
