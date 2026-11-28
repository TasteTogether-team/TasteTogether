// ignore_for_file: deprecated_member_use
import 'package:get/get.dart';
import 'package:tastetogether/models/notification_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/notification_service.dart';

class NotificationsViewModel extends GetxController {
  final RxList<AppNotification> items = <AppNotification>[].obs;

  /// true jab tak list aa rahi hai
  final RxBool isLoading = false.obs;

  final _service = NotificationService();

  List<AppNotification> get unread => items.where((n) => n.isUnread).toList();
  List<AppNotification> get earlier => items.where((n) => !n.isUnread).toList();

  /// Home ke bell par laal dot isi se dikhta hai
  int get unreadCount => unread.length;

  @override
  void onInit() {
    super.onInit();
    fetch();
  }

  /// Home khulte waqt, Notifications screen khulte waqt, aur pull to refresh
  Future<void> fetch() async {
    isLoading.value = true;
    try {
      items.assignAll(await _service.getNotifications());
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Aik notification par tap: turant read, server fail kare to wapas unread
  Future<void> markRead(String id) async {
    final i = items.indexWhere((n) => n.id == id);
    if (i == -1 || !items[i].isUnread) return;

    items[i] = items[i].copyWith(isUnread: false);
    try {
      await _service.markRead(id);
    } on ApiException catch (e) {
      _setUnread(id);
      _showError(e.message);
    } catch (_) {
      _setUnread(id);
    }
  }

  /// Screen band hone par "New" wali sab read ho jati hain
  Future<void> markAllRead() async {
    if (unreadCount == 0) return;

    final before = items.toList();
    items.assignAll([for (final n in items) n.copyWith(isUnread: false)]);
    try {
      await _service.markAllRead();
    } on ApiException catch (e) {
      items.assignAll(before);
      _showError(e.message);
    } catch (_) {
      items.assignAll(before);
    }
  }

  void _setUnread(String id) {
    final i = items.indexWhere((n) => n.id == id);
    if (i != -1) items[i] = items[i].copyWith(isUnread: true);
  }

  void _showError(String message) {
    Get.snackbar('Oops', message, snackPosition: SnackPosition.BOTTOM);
  }
}
