import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/user_activity/notificationapimodel/notification_pref_model.dart';
import 'package:tastetogether/services/api/token_storage.dart';
import 'package:tastetogether/services/api_services/notification_service.dart';
import 'package:tastetogether/services/api_services/user_service.dart';
import 'package:tastetogether/viewmodels/user_activity/notification_viewmodel.dart';
import 'package:tastetogether/views/user_activity/notifications.dart';

class FcmService {
  FcmService._();
  static final FcmService to = FcmService._();

  static const String tokensCollection = 'fcm_tokens';

  bool ready = false;

  String? myId;
  String? myName;

  StreamSubscription<String>? tokenRefreshSubscription;
  bool isListening = false;

  Future<void> initFirebase() async {
    try {
      await Firebase.initializeApp();
      ready = true;
      listenForMessages();
    } catch (e) {
      ready = false;
      debugPrint('FCM: Firebase init failed, push disabled. $e');
    }
  }

  void listenForMessages() {
    if (isListening) return;
    isListening = true;

    FirebaseMessaging.onMessage.listen(onForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen((_) => openNotificationsScreen());

    FirebaseMessaging.instance.getInitialMessage().then((m) {
      if (m != null) {
        Future.delayed(const Duration(milliseconds: 1500), openNotificationsScreen);
      }
    });
  }

  void startListening() {
    if (!ready) return;
    listenForMessages();
  }

  Future<void> register() async {
    if (!ready || !TokenStorage.hasToken) return;
    try {
      await FirebaseMessaging.instance.requestPermission();

      final me = await UserService().getMyProfile();
      myId = me.id;
      myName = me.fullName.isNotEmpty ? me.fullName : me.username;

      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await saveToken(token);

      try {
        final prefs = await NotificationsService().getNotificationPreferences();
        await savePrefs(prefs.push);
      } catch (_) {}

      tokenRefreshSubscription ??= FirebaseMessaging.instance.onTokenRefresh.listen(saveToken);
    } catch (e) {
      debugPrint('FCM: register failed. $e');
    }
  }

  Future<void> saveToken(String token) async {
    final id = myId;
    if (id == null) return;
    await FirebaseFirestore.instance.collection(tokensCollection).doc(id).set({
      'token': token,
      'platform': defaultTargetPlatform.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> savePrefs(NotificationPushPreferences p) async {
    final id = myId;
    if (!ready || id == null) return;
    try {
      await FirebaseFirestore.instance.collection(tokensCollection).doc(id).set(
        {
          'prefs': {
            'likes': p.likes,
            'saves': p.saves,
            'follows': p.follows,
            'comments': p.comments,
          },
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('FCM: save prefs failed. $e');
    }
  }

  Future<void> unregister() async {
    if (!ready) return;
    final id = myId;
    myId = null;
    myName = null;
    await tokenRefreshSubscription?.cancel();
    tokenRefreshSubscription = null;
    try {
      if (id != null) {
        await FirebaseFirestore.instance
            .collection(tokensCollection)
            .doc(id)
            .delete()
            .timeout(const Duration(seconds: 3));
      }
      await FirebaseMessaging.instance.deleteToken().timeout(
        const Duration(seconds: 3),
      );
    } catch (e) {
      debugPrint('FCM: unregister failed. $e');
    }
  }

  void onForegroundMessage(RemoteMessage m) {
    if (Get.isRegistered<NotificationsViewModel>()) {
      Get.find<NotificationsViewModel>().fetchNotifications();
    }
    final n = m.notification;
    if (n != null) {
      Get.snackbar(
        n.title ?? 'TasteTogether',
        n.body ?? '',
        snackPosition: SnackPosition.TOP,
        onTap: (_) => openNotificationsScreen(),
      );
    }
  }

  void openNotificationsScreen() {
    if (!TokenStorage.hasToken) return;
    Get.to(() => Notifications());
  }
}
