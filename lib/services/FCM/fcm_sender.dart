import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:googleapis_auth/auth_io.dart';
import 'package:tastetogether/services/api_services/review_service.dart';
import 'package:tastetogether/services/FCM/fcm_service.dart';

class FcmSender {
  FcmSender._();

  static const String serviceAccountAsset = 'assets/firebase/service_account.json';
  static const List<String> messagingScopes = [
    'https://www.googleapis.com/auth/firebase.messaging',
  ];

  static AuthClient? authClient;
  static String? projectId;

  static Future<AuthClient?> ensureClient() async {
    if (authClient != null) return authClient;
    try {
      final raw = await rootBundle.loadString(serviceAccountAsset);
      final map = jsonDecode(raw) as Map<String, dynamic>;
      projectId = map['project_id'] as String?;
      authClient = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(map),
        messagingScopes,
      );
      return authClient;
    } catch (e) {
      debugPrint('FCM: service account load failed. $e');
      return null;
    }
  }

  static String get senderName => FcmService.to.myName ?? 'Someone';

  static Future<void> send({
    required String toUserId,
    required String title,
    required String body,
    required String pref,
    Map<String, String> data = const {},
  }) async {
    if (!FcmService.to.ready) return;
    if (toUserId.isEmpty || toUserId == FcmService.to.myId) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection(FcmService.tokensCollection)
          .doc(toUserId)
          .get();
      final token = doc.data()?['token'] as String?;
      if (token == null || token.isEmpty) return;

      final prefs = doc.data()?['prefs'];
      if (prefs is Map && prefs[pref] == false) return;

      final client = await ensureClient();
      if (client == null || projectId == null) return;

      final res = await client.post(
        Uri.parse(
          'https://fcm.googleapis.com/v1/projects/$_projectId/messages:send',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': {
            'token': token,
            'notification': {'title': title, 'body': body},
            'data': data,
            'android': {'priority': 'HIGH'},
          },
        }),
      );
      if (res.statusCode != 200) {
        debugPrint('FCM: send failed ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      debugPrint('FCM: send error. $e');
    }
  }

  static Future<void> notifyLike({
    required String toUserId,
    required String dishName,
  }) {
    return send(
      toUserId: toUserId,
      title: 'TasteTogether',
      body: dishName.isEmpty
          ? '$_me liked your review.'
          : '$_me liked your review of $dishName.',
      pref: 'likes',
      data: {'type': 'like'},
    );
  }

  static Future<void> notifySave({
    required String toUserId,
    required String dishName,
  }) {
    return send(
      toUserId: toUserId,
      title: 'TasteTogether',
      body: dishName.isEmpty
          ? '$_me saved your review.'
          : '$_me saved your review of $dishName.',
      pref: 'saves',
      data: {'type': 'save'},
    );
  }

  static Future<void> notifyComment({
    required String reviewId,
    String? parentAuthorId,
  }) async {
    try {
      final review = await ReviewService().getReview(reviewId);
      final dish = review.dish.name;
      final data = {'type': 'comment', 'targetId': reviewId};

      final parentId = parentAuthorId ?? '';
      final isReply = parentId.isNotEmpty;
      if (isReply) {
        await send(
          toUserId: parentId,
          title: 'TasteTogether',
          body: '$_me replied to your comment.',
          pref: 'comments',
          data: data,
        );
      }
      if (!isReply || parentId != review.userId) {
        await send(
          toUserId: review.userId,
          title: 'TasteTogether',
          body: dish.isEmpty
              ? '$_me commented on your review.'
              : '$_me commented on your review of $dish.',
          pref: 'comments',
          data: data,
        );
      }
    } catch (e) {
      debugPrint('FCM: comment push failed. $e');
    }
  }

  static Future<void> notifyFollow({required String toUserId}) {
    return send(
      toUserId: toUserId,
      title: 'TasteTogether',
      body: '$_me started following you.',
      pref: 'follows',
      data: {'type': 'follow'},
    );
  }
}
