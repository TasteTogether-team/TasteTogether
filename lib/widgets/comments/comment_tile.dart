// Used in the Comments screen.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_model.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/helpers.dart';
import 'package:tastetogether/widgets/common/user_avatar.dart';

String commentInitials(CommentModel c) {
  final name = c.author.fullName.trim().isNotEmpty
      ? c.author.fullName
      : c.author.username;
  final initials = UserAvatar.initialsOf(name);
  return initials.isEmpty ? '?' : initials;
}

Color? commentAvatarColor(CommentModel c) {
  final hex = c.author.avatarColor;
  if (hex == null || hex.isEmpty) return null;
  return colorFromHex(hex, fallback: AppColors.primary);
}

class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.onLike,
    this.onReply,
    this.currentUserId,
    this.onDelete,
  });

  final CommentModel comment;
  final VoidCallback onLike;
  final VoidCallback? onReply;

  final String? currentUserId;
  final ValueChanged<CommentModel>? onDelete;

  bool isOwnComment(CommentModel c) =>
      onDelete != null && currentUserId != null && c.userId == currentUserId;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: isOwnComment(comment) ? () => onDelete!(comment) : null,
      child: Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.w,
        children: [
          UserAvatar(
            initials: commentInitials(comment),
            size: 36,
            fontSize: 13,
            color: commentAvatarColor(comment),
            imageUrl: comment.author.avatarUrl,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameLine(comment: comment),
                Body(text: comment.text),
                SizedBox(
                  height: 44.h,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onReply,
                      child: Text(
                        'Reply',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                for (final reply in comment.replies)
                  ReplyTile(
                    reply: reply,
                    onLongPress: isOwnComment(reply) ? () => onDelete!(reply) : null,
                  ),
              ],
            ),
          ),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onLike,
            child: SizedBox(
              width: 44.r,
              height: 44.r,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    comment.isLiked ? Icons.favorite : Icons.favorite_border,
                    size: 18.r,
                    color: comment.isLiked
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                  Text(
                    '${comment.likeCount}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class NameLine extends StatelessWidget {
  const NameLine({super.key, required this.comment});

  final CommentModel comment;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6.w,
      children: [
        Flexible(
          child: Text(
            comment.author.username,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              height: 20 / 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (comment.isAuthorReply)
          Container(
            height: 18.h,
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(999.r),
            ),
            child: Text(
              'Author',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        Text(
          '· ${formatTimeAgo(comment.createdAt.toIso8601String())}',
          maxLines: 1,
          style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class Body extends StatelessWidget {
  const Body({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 2.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14.sp,
          height: 21 / 14,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class ReplyTile extends StatelessWidget {
  const ReplyTile({super.key, required this.reply, this.onLongPress});

  final CommentModel reply;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: onLongPress,
      child: Padding(
      padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.w,
        children: [
          UserAvatar(
            initials: commentInitials(reply),
            size: 28,
            fontSize: 11,
            color: commentAvatarColor(reply),
            imageUrl: reply.author.avatarUrl,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameLine(comment: reply),
                Body(text: reply.text),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
