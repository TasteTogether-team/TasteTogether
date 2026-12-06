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
import 'package:tastetogether/utils/app_snack.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/helpers.dart';

import '../common/action_sheet.dart';
import '../common/confirm_sheet.dart';
import 'post_card.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class FeedList extends StatelessWidget {
  const FeedList({
    super.key,
    required this.posts,
    required this.onLike,
    required this.onSave,
    required this.onRefresh,
    required this.emptyState,
    this.isLoading,
    this.onLoadMore,
    this.isLoadingMore,
  });

  final RxList<Post> posts;
  final ValueChanged<String> onLike; // post id
  final ValueChanged<String> onSave; // post id
  final Future<void> Function() onRefresh;

  /// list khali ho to ye dikhta hai
  final Widget emptyState;

  /// true aur list khali ho to emptyState ki jagah spinner dikhta hai
  final RxBool? isLoading;

  /// list ke end ke qareeb pahunchne par agla page
  final VoidCallback? onLoadMore;

  /// agla page load ho raha ho to neeche spinner
  final RxBool? isLoadingMore;

  void openProfile(Post p) {
    Get.to(() => PublicProfile(userId: p.userId));
  }

  /// Sirf apni review delete ho sakti hai
  bool isMine(Post post) =>
      Get.isRegistered<UserViewModel>() &&
      Get.find<UserViewModel>().currentUser.value?.id == post.userId;

  /// API: DELETE /api/reviews/{id}
  Future<void> deleteReview(Post post) async {
    try {
      await ReviewService().deleteReview(post.id);
      posts.removeWhere((x) => x.id == post.id);
      onRefresh();
    } catch (e) {
      AppSnack.error(
        e is ApiException ? e.message : l10n.couldNotDeleteReview,
        title: l10n.oops,
      );
    }
  }

  /// Post ki dish save hai ya nahi (SavedStateStore se, sab screens mein ek jaisi)
  bool isDishSaved(Post post) {
    // map hamesha parhta hai (dishId khali ho tab bhi), taake Obx ko observable mile
    final state = SavedStateStore.to.dishes[post.dishId ?? ''];
    return state ?? false;
  }

  /// Teen dots ke sheet mein sirf wohi options jin ki API hai:
  /// dish save / unsave, profile, aur apni review delete.
  void openOptions(Post post) {
    final saved = isDishSaved(post);
    ActionSheet.show([
      if ((post.dishId ?? '').isNotEmpty)
        SheetAction(
          icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          label: saved ? l10n.unsaveDish : l10n.saveDish,
          onTap: () => onSave(post.id),
        ),
      SheetAction(
        icon: Icons.person_outline_rounded,
        label: l10n.viewUser(post.username),
        onTap: () => openProfile(post),
      ),
      if (isMine(post))
        SheetAction(
          icon: Icons.delete_outline_rounded,
          label: l10n.deleteReview,
          destructive: true,
          onTap: () => ConfirmSheet.show(
            title: l10n.deleteReviewQuestion,
            message: l10n.deleteReviewBody,
            confirmLabel: l10n.delete,
            onConfirm: () => deleteReview(post),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (posts.isEmpty) {
        if (isLoading?.value ?? false) {
          return  Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }
        // pull to refresh khali list par bhi chale
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: emptyState,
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
            // list chhoti ho tab bhi pull-to-refresh chale
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.r),
            itemCount: posts.length + ((isLoadingMore?.value ?? false) ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == posts.length) {
                return Padding(
                  padding: EdgeInsets.only(top: 16.h),
                  child:  Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              final p = posts[i];
              // cards ke beech 16 gap, last card ke baad nahi
              return Padding(
                padding: EdgeInsets.only(
                  bottom: i == posts.length - 1 ? 0 : 16.h,
                ),
                // Obx: dish Dish / Saved screen se save ho to bookmark yahan bhi badle
                child: Obx(
                  () => PostCard(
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
                    // Design: review ke "more" par Restaurant (Comments sirf comment icon se)
                    onTap: () => Get.to(
                      () => ResturantDetails(restaurantId: p.restaurantId),
                    ),
                    onUserTap: () => openProfile(p),
                    onMore: () => openOptions(p),
                    onLike: () => onLike(p.id),
                    onSave: () => onSave(p.id),
                    onComment: () => Get.to(() => Comments(post: p)),
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
  }
}
