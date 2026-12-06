// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/utils/helpers.dart';

import 'package:tastetogether/theme/appcolors.dart';

import 'package:tastetogether/widgets/common/user_avatar.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// Avatar + 3 stats (Reviews / Followers / Following) + naam + bio.
/// Profile aur Other user's profile dono yehi use karte hain.
class ProfileSummary extends StatelessWidget {
  const ProfileSummary({
    super.key,
    required this.profile,
    this.followerCount,
    this.avatarStyle = 1,
    this.bioWithLabel = false,
    this.onFollowersTap,
    this.onFollowingTap,
  });

  final UserModel profile;

  /// Follow / unfollow ke baad badla hua count; null ho to profile ka apna
  final int? followerCount;

  /// UserAvatar ka style: 1 = terracotta, 2 = charcoal
  final int avatarStyle;

  /// true ho to bio "Bio : bio" ki shakal mein dikhti hai (sirf apni profile
  /// screen ke liye). Doosre user ki profile par false rehta hai.
  final bool bioWithLabel;
  final VoidCallback? onFollowersTap;
  final VoidCallback? onFollowingTap;

  static String initials(UserModel user) {
    final source = user.fullName.trim().isNotEmpty
        ? user.fullName
        : user.username;
    final parts = source
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 20.w,
          children: [
            UserAvatar(
              initials: initials(profile),
              color: (profile.avatarColor ?? '').isEmpty
                  ? null
                  : colorFromHex(
                      profile.avatarColor,
                      fallback: AppColors.primary,
                    ),
              size: 88,
              fontSize: 30,
              style: avatarStyle,
              imageUrl: profile.avatarUrl,
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Stat(
                    value: compactCount(profile.reviewCount),
                    label: l10n.reviews,
                  ),
                  Stat(
                    value: compactCount(followerCount ?? profile.followerCount),
                    label: l10n.followers,
                    onTap: onFollowersTap,
                  ),
                  Stat(
                    value: compactCount(profile.followingCount),
                    label: l10n.following,
                    onTap: onFollowingTap,
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.only(top: 12.h),
          child: Text(
            profile.fullName,
            style: TextStyle(
              fontSize: 18.sp,
              height: 24 / 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (!bioWithLabel || profile.bio.trim().isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Text(
              bioWithLabel ? l10n.bioLine(profile.bio.trim()) : profile.bio,
              style: TextStyle(
                fontSize: 14.sp,
                height: 21 / 14,
                color: AppColors.textPrimary,
              ),
            ),
          ),
      ],
    );
  }
}

class Stat extends StatelessWidget {
  const Stat({super.key, required this.value, required this.label, this.onTap});

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        spacing: 2.h,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
