// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_model.dart';

import 'package:tastetogether/models/main_application/post_models.dart';
import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/helpers.dart';
import 'package:tastetogether/viewmodels/main_application/comment_viewmodel.dart';

import 'package:tastetogether/widgets/comments/comment_tile.dart';
import 'package:tastetogether/widgets/comments/post_summary_card.dart';
import 'package:tastetogether/widgets/common/action_sheet.dart';
import 'package:tastetogether/widgets/common/empty_state.dart';
import 'package:tastetogether/widgets/common/user_avatar.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

class Comments extends StatelessWidget {
  Comments({super.key, required this.post});

  final Post post;

  // har review ka apna controller (tag = review id)
  late final CommentsViewModel controller = Get.put(
    CommentsViewModel(reviewId: post.id, initialCount: post.comments),
    tag: post.id,
  );

  /// Apne comment par long press: delete ka sheet
  void confirmDelete(CommentModel c) {
    ActionSheet.show([
      SheetAction(
        icon: Icons.delete_outline_rounded,
        label: l10n.deleteComment,
        destructive: true,
        onTap: () => controller.deleteOwn(c),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: Icon(Icons.arrow_back_rounded, size: 24.r),
        ),
        title: Row(
          spacing: 4.w,
          children: [
            Text(
              l10n.comments,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: tracking(-0.2),
              ),
            ),
            Obx(
              () => Text(
                lnum(controller.totalCount),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        shape:  Border(bottom: BorderSide(color: AppColors.border)),
      ),
      body: Column(
        children: [
          PostSummaryCard(post: post),

          // comments list
          Expanded(
            child: Obx(() {
              final items = controller.comments;
              final myId = controller.currentUser.value?.id;

              if (items.isEmpty) {
                if (controller.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                final failed = controller.errorMessage.value.isNotEmpty;
                return SingleChildScrollView(
                  child: failed
                      ? EmptyState(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: l10n.couldNotLoadComments,
                          message: controller.errorMessage.value,
                          actionLabel: l10n.tryAgain,
                          onAction: () =>
                              controller.fetchComments(controller.reviewId),
                        )
                      : EmptyState(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: l10n.noCommentsYet,
                          message: l10n.startConversation,
                          actionLabel: l10n.addComment,
                          onAction: controller.focusNode.requestFocus,
                        ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => controller.refreshComments(controller.reviewId),
                child: ListView.builder(
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final c = items[i];
                    return CommentTile(
                      key: ValueKey(c.id),
                      comment: c,
                      currentUserId: myId,
                      onLike: () => controller.toggleLike(c),
                      onReply: () => controller.startReply(c),
                      onDelete: confirmDelete,
                    );
                  },
                ),
              );
            }),
          ),

          // "Replying to @user" bar
          Obx(() {
            final parent = controller.replyingTo.value;
            if (parent == null) return const SizedBox.shrink();
            return Container(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 8.h, 8.w, 8.h),
              decoration:  BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.replyingTo(parent.author.username),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: controller.cancelReply,
                    icon: Icon(Icons.close_rounded, size: 18.r),
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            );
          }),

          // add comment bar
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
            decoration:  BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                spacing: 10.w,
                children: [
                  Obx(() {
                    final me = controller.currentUser.value;
                    final name = me == null
                        ? ''
                        : (me.fullName.trim().isNotEmpty
                              ? me.fullName
                              : me.username);
                    final color = me?.avatarColor;
                    return UserAvatar(
                      initials: UserAvatar.initialsOf(name),
                      imageUrl: me?.avatarUrl,
                      style: 1,
                      fontSize: 13,
                      color: color == null || color.isEmpty
                          ? null
                          : colorFromHex(color, fallback: AppColors.primary),
                    );
                  }),
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: TextField(
                        controller: controller.textController,
                        focusNode: controller.focusNode,
                        onSubmitted: (_) => controller.submit(),
                        textInputAction: TextInputAction.send,
                        cursorColor: AppColors.primary,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.addComment,
                          hintStyle: TextStyle(
                            fontSize: 15.sp,
                            color: AppColors.textMuted,
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999.r),
                            borderSide:  BorderSide(
                              color: AppColors.fieldBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999.r),
                            borderSide:  BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: controller.submit,
                      child: SizedBox(
                        width: 44.r,
                        height: 44.r,
                        child: Obx(
                          () => controller.isAddingComment.value
                              ? Padding(
                                  padding: EdgeInsets.all(12.r),
                                  child:  CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.surface,
                                  ),
                                )
                              : Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20.r,
                                  color: AppColors.surface,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
