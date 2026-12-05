import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';

import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_follow_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_follower_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_following_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_reviews_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api/token_storage.dart';
import 'package:tastetogether/services/api_services/user_service.dart';
import 'package:tastetogether/services/fcm/fcm_sender.dart';

/// Users API: my profile, other profile, reviews, followers, following, follow.
///
/// Pehle ek hi `isLoading` tha jo doosri call ko chup chaap rok deta tha
/// (Public Profile par profile + reviews + followers ek saath chalte hain).
/// Ab har kaam ka apna loading flag hai, aur follow state har user ke liye
/// alag (id ke hisaab se) hai.
class UserViewModel extends GetxController {
  final UserService userService = UserService();
  static const int pageSize = 20;

  // ---------------- Profile ----------------
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final Rxn<UserModel> viewedUser = Rxn<UserModel>();

  // ---------------- Lists ----------------
  final RxList<UserReviewModel> userReviews = <UserReviewModel>[].obs;
  final RxList<FollowerUserModel> userFollowers = <FollowerUserModel>[].obs;
  final RxList<FollowingUserModel> userFollowing = <FollowingUserModel>[].obs;

  final reviewsPage = 1.obs;
  final followersPage = 1.obs;
  final followingPage = 1.obs;

  final hasMoreReviews = true.obs;
  final hasMoreFollowers = true.obs;
  final hasMoreFollowing = true.obs;

  // ---------------- Follow state (per user id) ----------------
  final RxMap<String, bool> followStates = <String, bool>{}.obs;
  final RxMap<String, int> followerCounts = <String, int>{}.obs;
  final RxSet<String> followingInFlight = <String>{}.obs;

  // ---------------- Loading flags (har kaam ka apna) ----------------
  final isProfileLoading = false.obs;
  final isUpdatingProfile = false.obs;
  final isViewedUserLoading = false.obs;
  final isReviewsLoading = false.obs;
  final isFollowersLoading = false.obs;
  final isFollowingLoading = false.obs;

  final errorMessage = ''.obs;

  /// Purane code ke liye: koi bhi kaam chal raha ho.
  bool get isLoading =>
      isProfileLoading.value ||
      isUpdatingProfile.value ||
      isViewedUserLoading.value ||
      isReviewsLoading.value ||
      isFollowersLoading.value ||
      isFollowingLoading.value;

  // =========================== Profile ===========================

  Future<void> loadProfile() async {
    if (!TokenStorage.hasToken) return;
    await _run(isProfileLoading, () async {
      final user = await userService.getMyProfile();
      currentUser.value = user;
    });
  }

  /// PATCH /users/me. Kamyabi par true.
  Future<bool> updateProfile(Map<String, dynamic> changes) async {
    var ok = false;
    await _run(isUpdatingProfile, () async {
      currentUser.value = await userService.updateMyProfile(body: changes);
      ok = true;
      _showSuccess('Profile updated successfully.');
    });
    return ok;
  }

  Future<void> loadUserById(String otherUserId) async {
    if (otherUserId.isEmpty) return;
    await _run(isViewedUserLoading, () async {
      final user = await userService.getUserById(otherUserId);
      viewedUser.value = user;
      _seedFollow(user.id, user.isFollowing, user.followerCount);
    });
  }

  // =========================== Reviews ===========================

  Future<void> loadUserReviews({
    required String otherUserId,
    int page = 1,
    int limit = pageSize,
  }) async {
    if (otherUserId.isEmpty) return;
    await _run(isReviewsLoading, () async {
      final response = await userService.getUserReviews(
        otherUserId: otherUserId,
        page: page,
        limit: limit,
      );
      if (page == 1) {
        userReviews.assignAll(response.reviews);
      } else {
        _appendUnique(userReviews, response.reviews, (r) => r.id);
      }
      reviewsPage.value = response.page;
      hasMoreReviews.value = response.reviews.length >= response.limit;
    });
  }

  Future<void> loadMoreUserReviews(String otherUserId) async {
    if (isReviewsLoading.value || !hasMoreReviews.value) return;
    await loadUserReviews(otherUserId: otherUserId, page: reviewsPage.value + 1);
  }

  // =========================== Followers ===========================

  Future<void> loadUserFollowers({
    required String otherUserId,
    String q = '',
    int page = 1,
    int limit = pageSize,
  }) async {
    if (otherUserId.isEmpty) return;
    await _run(isFollowersLoading, () async {
      final response = await userService.getUserFollowers(
        otherUserId: otherUserId,
        q: q,
        page: page,
        limit: limit,
      );
      if (page == 1) {
        userFollowers.assignAll(response.users);
      } else {
        _appendUnique(userFollowers, response.users, (u) => u.id);
      }
      for (final u in response.users) {
        _seedFollow(u.id, u.isFollowing, u.followerCount);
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

  // =========================== Following ===========================

  Future<void> loadUserFollowing({
    required String otherUserId,
    String q = '',
    int page = 1,
    int limit = pageSize,
  }) async {
    if (otherUserId.isEmpty) return;
    await _run(isFollowingLoading, () async {
      final response = await userService.getUserFollowing(
        otherUserId: otherUserId,
        q: q,
        page: page,
        limit: limit,
      );
      if (page == 1) {
        userFollowing.assignAll(response.users);
      } else {
        _appendUnique(userFollowing, response.users, (u) => u.id);
      }
      for (final u in response.users) {
        _seedFollow(u.id, u.isFollowing, u.followerCount);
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

  // =========================== Follow / Unfollow ===========================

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
      _followAction(otherUserId, () {
        return userService.postUserFollow(otherUserId: otherUserId);
      });

  Future<void> unfollowUser(String otherUserId) =>
      _followAction(otherUserId, () {
        return userService.deleteUserFollow(otherUserId: otherUserId);
      });

  Future<void> _followAction(
    String otherUserId,
    Future<UserFollowModel> Function() request,
  ) async {
    if (otherUserId.isEmpty || followingInFlight.contains(otherUserId)) return;
    followingInFlight.add(otherUserId);
    try {
      final response = await request();
      _seedFollow(otherUserId, response.isFollowing, response.followerCount);
      if (response.isFollowing) FcmSender.notifyFollow(toUserId: otherUserId);
    } on ApiException catch (error) {
      _showError(error.message);
    } on FormatException {
      _showError('Invalid server response. Please try again.');
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      followingInFlight.remove(otherUserId);
    }
  }

  void _seedFollow(String id, bool isFollowing, int followerCount) {
    if (id.isEmpty) return;
    followStates[id] = isFollowing;
    followerCounts[id] = followerCount;
  }

  // =========================== Helpers ===========================

  void _appendUnique<T>(
    RxList<T> target,
    List<T> incoming,
    String Function(T) idOf,
  ) {
    final existing = target.map(idOf).toSet();
    for (final item in incoming) {
      if (existing.add(idOf(item))) target.add(item);
    }
  }

  /// Sirf us flag ko guard karta hai jo is kaam ka hai, doosre kaam nahi rukte.
  Future<void> _run(RxBool flag, Future<void> Function() operation) async {
    if (flag.value) return;
    flag.value = true;
    errorMessage.value = '';
    try {
      await operation();
    } on ApiException catch (error) {
      errorMessage.value = error.message;
      _showError(error.message);
    } on FormatException {
      errorMessage.value = 'Invalid server response. Please try again.';
      _showError(errorMessage.value);
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      _showError(errorMessage.value);
    } finally {
      flag.value = false;
    }
  }

  void _showSuccess(String message) {
    AppSnack.success(message);
  }

  void _showError(String message) {
    AppSnack.error(message);
  }

  // =========================== Clear ===========================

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
