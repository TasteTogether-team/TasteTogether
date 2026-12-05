// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/models/user_activity/person_model.dart';

import 'package:tastetogether/theme/appcolors.dart';
import 'package:tastetogether/utils/helpers.dart';

import 'package:tastetogether/widgets/common/user_avatar.dart';

import 'follow_button.dart';

/// Followers / Following list ki row: avatar + naam/username + Follow button
class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
    required this.onToggleFollow,
    required this.isFollowing,
  });

  final Person person;
  final VoidCallback onTap;
  final VoidCallback onToggleFollow;

  /// Live follow status (follow / unfollow ke baad badalta hai)
  final bool isFollowing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        spacing: 12.w,
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Row(
                spacing: 12.w,
                children: [
                  UserAvatar(
                    initials: person.initials,
                    size: 48,
                    fontSize: 16,
                    imageUrl: person.avatarUrl,
                    color: (person.avatarColor ?? '').isEmpty
                        ? null
                        : colorFromHex(
                            person.avatarColor,
                            fallback: AppColors.primary,
                          ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          person.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          person.username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          FollowButton(
            compact: true,
            isFollowing: isFollowing,
            onPressed: onToggleFollow,
          ),
        ],
      ),
    );
  }
}
