import 'package:get/get.dart';

import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_follow_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_follower_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_following_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_reviews_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api/token_storage.dart';
import 'package:tastetogether/services/api_services/user_service.dart';
import 'package:tastetogether/services/FCM/fcm_sender.dart';

class UserViewModel extends GetxController {
  final UserService userService = UserService();
  static const int pageSize = 20;

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final Rxn<UserModel> viewedUser = Rxn<UserModel>();

  final RxList<UserReviewModel> userReviews = <UserReviewModel>[].obs;
  final RxList<FollowerUserModel> userFollowers = <FollowerUserModel>[].obs;
  final RxList<FollowingUserModel> userFollowing = <FollowingUserModel>[].obs;

  final reviewsPage = 1.obs;
  final followersPage = 1.obs;
  final followingPage = 1.obs;

  final hasMoreReviews = true.obs;
  final hasMoreFollowers = true.obs;
  final hasMoreFollowing = true.obs;

  final RxMap<String, bool> followStates = <String, bool>{}.obs;
  final RxMap<String, int> followerCounts = <String, int>{}.obs;
  final RxSet<String> followingInFlight = <String>{}.obs;

  final isProfileLoading = false.obs;
  final isUpdatingProfile = false.obs;
  final isViewedUserLoading = false.obs;
  final isReviewsLoading = false.obs;
  final isFollowersLoading = false.obs;
  final isFollowingLoading = false.obs;

  final errorMessage = ''.obs;

  bool get isLoading =>
      isProfileLoading.value ||
      isUpdatingProfile.value ||
      isViewedUserLoading.value ||
      isReviewsLoading.value ||
      isFollowersLoading.value ||
      isFollowingLoading.value;

  Future<void> loadProfile() async {
    if (!TokenStorage.hasToken) return;
    await runWithLoading(isProfileLoading, () async {
      final user = await userService.getMyProfile();
      currentUser.value = user;
    });
  }

  Future<bool> updateProfile(Map<String, dynamic> changes) async {
    var ok = false;
    await runWithLoading(isUpdatingProfile, () async {
      currentUser.value = await userService.updateMyProfile(body: changes);
      ok = true;
      showSuccess('Profile updated successfully.');
    });
    return ok;
  }

  Future<void> loadUserById(String otherUserId) async {
    if (otherUserId.isEmpty) return;
    await runWithLoading(isViewedUserLoading, () async {
      final user = await userService.getUserById(otherUserId);
      viewedUser.value = user;
      seedFollowState(user.id, user.isFollowing, user.followerCount);
    });
  }

  Future<void> loadUserReviews({
    required String otherUserId,
    int page = 1,
    int limit = pageSize,
  }) async {
    if (otherUserId.isEmpty) return;
    await runWithLoading(isReviewsLoading, () async {
      final response = await userService.getUserReviews(
        otherUserId: otherUserId,
        page: page,
        limit: limit,
      );
      if (page == 1) {
        userReviews.assignAll(response.reviews);
      } else {
        appendUnique(userReviews, response.reviews, (r) => r.id);
      }
      reviewsPage.value = response.page;
      hasMoreReviews.value = response.reviews.length >= response.limit;
    });
  }

  Future<void> loadMoreUserReviews(String otherUserId) async {
    if (isReviewsLoading.value || !hasMoreReviews.value) return;
    await loadUserReviews(otherUserId: otherUserId, page: reviewsPage.value + 1);
  }

  Future<void> loadUserFollowers({
    required String otherUserId,
    String q = '',
    int page = 1,
    int limit = pageSize,
  }) async {
    if (otherUserId.isEmpty) return;
    await runWithLoading(isFollowersLoading, () async {
      final response = await userService.getUserFollowers(
        otherUserId: otherUserId,
        q: q,
        page: page,
        limit: limit,
      );
      if (page == 1) {
        userFollowers.assignAll(response.users);
      } else {
        appendUnique(userFollowers, response.users, (u) => u.id);
      }
      for (final u in response.users) {
        seedFollowState(u.id, u.isFollowing, u.followerCount);
      }
      followersPage.value = response.page;
      hasMoreFollowers.value = response.users.length >= response.limit;
    });
  }

  Future<void> loadMoreFollowers(String otherUserId, {String q = ''}) async {
    if (isFollowersLoading.value || !hasMoreFollowers.value) return;
    await loadUserFollowers(
      otherUserId: otherUserId,
      q: q,
      page: followersPage.value + 1,
    );
  }

  Future<void> loadUserFollowing({
    required String otherUserId,
    String q = '',
    int page = 1,
    int limit = pageSize,
  }) async {
    if (otherUserId.isEmpty) return;
    await runWithLoading(isFollowingLoading, () async {
      final response = await userService.getUserFollowing(
        otherUserId: otherUserId,
        q: q,
        page: page,
        limit: limit,
      );
      if (page == 1) {
        userFollowing.assignAll(response.users);
      } else {
        appendUnique(userFollowing, response.users, (u) => u.id);
      }
      for (final u in response.users) {
        seedFollowState(u.id, u.isFollowing, u.followerCount);
      }
      followingPage.value = response.page;
      hasMoreFollowing.value = response.users.length >= response.limit;
    });
  }

  Future<void> loadMoreFollowing(String otherUserId, {String q = ''}) async {
    if (isFollowingLoading.value || !hasMoreFollowing.value) return;
    await loadUserFollowing(
      otherUserId: otherUserId,
      q: q,
      page: followingPage.value + 1,
    );
  }

  bool isFollowingUser(String userId, {bool fallback = false}) =>
      followStates[userId] ?? fallback;

  int followerCountOf(String userId, {int fallback = 0}) =>
      followerCounts[userId] ?? fallback;

  bool isFollowBusy(String userId) => followingInFlight.contains(userId);

  Future<void> toggleFollow(String userId, {bool fallback = false}) async {
    if (isFollowingUser(userId, fallback: fallback)) {
      await unfollowUser(userId);
    } else {
      await followUser(userId);
    }
  }

  Future<void> followUser(String otherUserId) =>
      runFollowAction(otherUserId, () {
        return userService.postUserFollow(otherUserId: otherUserId);
      });

  Future<void> unfollowUser(String otherUserId) =>
      runFollowAction(otherUserId, () {
        return userService.deleteUserFollow(otherUserId: otherUserId);
      });

  Future<void> runFollowAction(
    String otherUserId,
    Future<UserFollowModel> Function() request,
  ) async {
    if (otherUserId.isEmpty || followingInFlight.contains(otherUserId)) return;
    followingInFlight.add(otherUserId);
    try {
      final response = await request();
      seedFollowState(otherUserId, response.isFollowing, response.followerCount);
      if (response.isFollowing) FcmSender.notifyFollow(toUserId: otherUserId);
    } on ApiException catch (error) {
      showError(error.message);
    } on FormatException {
      showError('Invalid server response. Please try again.');
    } catch (_) {
      showError('Something went wrong. Please try again.');
    } finally {
      followingInFlight.remove(otherUserId);
    }
  }

  void seedFollowState(String id, bool isFollowing, int followerCount) {
    if (id.isEmpty) return;
    followStates[id] = isFollowing;
    followerCounts[id] = followerCount;
  }

  void appendUnique<T>(
    RxList<T> target,
    List<T> incoming,
    String Function(T) idOf,
  ) {
    final existing = target.map(idOf).toSet();
    for (final item in incoming) {
      if (existing.add(idOf(item))) target.add(item);
    }
  }

  Future<void> runWithLoading(RxBool flag, Future<void> Function() operation) async {
    if (flag.value) return;
    flag.value = true;
    errorMessage.value = '';
    try {
      await operation();
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      showError(error.message);
    } on FormatException {
      errorMessage.value = 'Invalid server response. Please try again.';
      showError(errorMessage.value);
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      showError(errorMessage.value);
    } finally {
      flag.value = false;
    }
  }

  void showSuccess(String message) {
    Get.snackbar('Success', message, snackPosition: SnackPosition.BOTTOM);
  }

  void showError(String message) {
    Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);
  }

  void clearProfile() {
    currentUser.value = null;
  }

  void clearViewedUser() {
    viewedUser.value = null;
  }

  void clearUserReviews() {
    userReviews.clear();
    reviewsPage.value = 1;
    hasMoreReviews.value = true;
  }

  void clearUserFollowers() {
    userFollowers.clear();
    followersPage.value = 1;
    hasMoreFollowers.value = true;
  }

  void clearUserFollowing() {
    userFollowing.clear();
    followingPage.value = 1;
    hasMoreFollowing.value = true;
  }

  void clearFollowData() {
    followStates.clear();
    followerCounts.clear();
    followingInFlight.clear();
  }
}
