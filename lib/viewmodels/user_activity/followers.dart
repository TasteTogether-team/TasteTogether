// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/user_activity/person_model.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';

/// Followers / Following screen ka controller: tabs aur search yahan hain,
/// lists aur follow / unfollow API wale UserViewModel se aate hain.
class FollowersViewModel extends GetxController
    with GetSingleTickerProviderStateMixin {
  FollowersViewModel({required this.userId, this.initialTab = 0});

  /// Jis user ke followers / following dikhane hain
  final String userId;
  final int initialTab;

  /// Public Profile wala hi controller (same userId tag), taake data aur
  /// follow status dono screens par aik jaise rahein
  late final UserViewModel user;

  late final TabController tabController;
  final RxInt currentTab = 0.obs;
  final RxString query = ''.obs;
  final searchController = TextEditingController();

  /// Search aur current tab ke hisaab se jo list dikhni hai
  List<Person> get visible {
    final source = currentTab.value == 0
        ? user.userFollowers.map(Person.fromFollower)
        : user.userFollowing.map(Person.fromFollowing);
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return source.toList();
    return source
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.username.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Current tab ki list load ho rahi hai
  bool get isListLoading => currentTab.value == 0
      ? user.isFollowersLoading.value
      : user.isFollowingLoading.value;

  @override
  void onInit() {
    super.onInit();
    user = Get.put(UserViewModel(), tag: userId);

    tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: initialTab,
    );
    currentTab.value = initialTab;
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        currentTab.value = tabController.index;
      }
    });

    // username aur counts (tabs ke labels) ke liye
    if (user.viewedUser.value?.id != userId) user.loadUserById(userId);
    user.loadUserFollowers(otherUserId: userId);
    user.loadUserFollowing(otherUserId: userId);
  }

  void search(String value) => query.value = value;

  void clearSearch() {
    searchController.clear();
    query.value = '';
  }

  bool isFollowing(Person person) =>
      user.isFollowingUser(person.id, fallback: person.isFollowing);

  void toggleFollow(Person person) =>
      user.toggleFollow(person.id, fallback: person.isFollowing);

  /// List ke end par agla page
  void loadMore() {
    if (currentTab.value == 0) {
      user.loadMoreFollowers(userId);
    } else {
      user.loadMoreFollowing(userId);
    }
  }

  /// Dono lists dobara load (error ke baad "Try again")
  void reload() {
    user.loadUserFollowers(otherUserId: userId);
    user.loadUserFollowing(otherUserId: userId);
  }

  @override
  void onClose() {
    tabController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
