import 'package:tastetogether/models/user_activity/userapimodel/user_follower_model.dart';
import 'package:tastetogether/models/user_activity/userapimodel/user_following_model.dart';

class Person {
  const Person({
    required this.id,
    required this.name,
    required this.username,
    required this.initials,
    required this.isFollowing,
    this.avatarColor,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String username;
  final String initials;

  final String? avatarColor;

  final String? avatarUrl;

  final bool isFollowing;

  static String buildInitials(String name, String username) {
    final source = name.trim().isNotEmpty ? name : username;
    final parts = source.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  factory Person.fromFollower(FollowerUserModel u) => Person(
    id: u.id,
    name: u.fullName,
    username: u.username,
    initials: buildInitials(u.fullName, u.username),
    avatarColor: u.avatarColor,
    avatarUrl: u.avatarUrl,
    isFollowing: u.isFollowing,
  );

  factory Person.fromFollowing(FollowingUserModel u) => Person(
    id: u.id,
    name: u.fullName,
    username: u.username,
    initials: buildInitials(u.fullName, u.username),
    avatarColor: u.avatarColor,
    avatarUrl: u.avatarUrl,
    isFollowing: u.isFollowing,
  );
}
