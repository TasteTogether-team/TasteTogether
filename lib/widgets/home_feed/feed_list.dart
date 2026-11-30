// Used in the Home Feed screen.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:tastetogether/models/main_application/post_models.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/viewmodels/shared/saved_state_store.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';
import 'package:tastetogether/views/main_application/comments.dart';
import 'package:tastetogether/views/main_application/resturant_details.dart';
import 'package:tastetogether/views/user_activity/public_profile.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/helpers.dart';

import '../common/action_sheet.dart';
import '../common/confirm_sheet.dart';
import '../common/empty_state.dart';
import 'post_card.dart';

class FeedList extends StatelessWidget {
  const FeedList({
    super.key,
    required this.posts,
    required this.onLike,
    required this.onSave,
    required this.onRefresh,
    required this.emptyState,
    this.isLoading,
    this.errorMessage,
    this.onLoadMore,
    this.isLoadingMore,
  });

  final RxList<Post> posts;
  final ValueChanged<String> onLike;
  final ValueChanged<String> onSave;
  final Future<void> Function() onRefresh;

  final Widget emptyState;

  final RxBool? isLoading;

  final RxString? errorMessage;

  final VoidCallback? onLoadMore;

  final RxBool? isLoadingMore;

  void openProfile(Post p) {
    Get.to(() => PublicProfile(userId: p.userId));
  }

  bool isOwnPost(Post p) =>
      Get.isRegistered<UserViewModel>() &&
      Get.find<UserViewModel>().currentUser.value?.id == p.userId;

  Future<void> deleteOwnReview(Post p) async {
    try {
      await ReviewService().deleteReview(p.id);
      posts.removeWhere((x) => x.id == p.id);
      onRefresh();
    } catch (e) {
      Get.snackbar(
        'Oops',
        e is ApiException ? e.message : 'Could not delete your review.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  bool isDishSaved(Post p) {
    final state = SavedStateStore.to.dishes[p.dishId ?? ''];
    return state ?? false;
  }

  void openOptions(Post p) {
    final saved = isDishSaved(p);
    ActionSheet.show([
      if ((p.dishId ?? '').isNotEmpty)
        SheetAction(
          icon: saved
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          label: saved ? 'Unsave dish' : 'Save dish',
          onTap: () => onSave(p.id),
        ),
      SheetAction(
        icon: Icons.person_outline_rounded,
        label: 'View ${p.username}',
        onTap: () => openProfile(p),
      ),
      if (isOwnPost(p))
        SheetAction(
          icon: Icons.delete_outline_rounded,
          label: 'Delete review',
          destructive: true,
          onTap: () => ConfirmSheet.show(
            title: 'Delete review?',
            message: 'This will permanently delete your review.',
            confirmLabel: 'Delete',
            onConfirm: () => deleteOwnReview(p),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (posts.isEmpty) {
        if (isLoading?.value ?? false) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final error = errorMessage?.value ?? '';

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: error.isEmpty
                ? emptyState
                : EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load posts',
                    message: error,
                    actionLabel: 'Try again',
                    onAction: onRefresh,
                  ),
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: onRefresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
              onLoadMore?.call();
            }
            return false;
          },
          child: ListView.builder(

            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.r),
            itemCount: posts.length + ((isLoadingMore?.value ?? false) ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == posts.length) {
                return Padding(
                  padding: EdgeInsets.only(top: 16.h),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              final p = posts[i];

              return Padding(
                padding: EdgeInsets.only(
                  bottom: i == posts.length - 1 ? 0 : 16.h,
                ),

                child: Obx(() => PostCard(
                  key: ValueKey(p.id),
                  username: p.username,
                  initials: p.initials,
                  restaurant: p.restaurant,
                  timeAgo: p.timeAgo,
                  dishName: p.dishName,
                  rating: p.rating,
                  review: p.review,
                  likes: p.likes,
                  comments: p.comments,
                  imageUrl: p.imageUrl,
                  avatarUrl: p.avatarUrl,
                  avatarColor: colorFromHex(
                    p.avatarColor,
                    fallback: AppColors.primary,
                  ),
                  isLiked: p.isLiked,
                  isSaved: isDishSaved(p),

                  onTap: () => Get.to(
                    () => ResturantDetails(restaurantId: p.restaurantId),
                  ),
                  onUserTap: () => openProfile(p),
                  onMore: () => openOptions(p),
                  onLike: () => onLike(p.id),
                  onSave: () => onSave(p.id),
                  onComment: () => Get.to(() => Comments(post: p)),
                )),
              );
            },
          ),
        ),
      );
    });
  }
}
