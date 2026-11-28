// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/comment_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/comment_service.dart';
import 'package:tastetogether/viewmodels/auth_controller.dart';
import 'package:tastetogether/viewmodels/main_application_models_home_feed_viewmodel_tabbar_view_model.dart';

class CommentsViewModel extends GetxController {
  CommentsViewModel({
    required this.postId,
    required int initialCount,
    this.postAuthorId = '',
  }) : totalCount = initialCount.obs;

  /// Jis review ke comments hain
  final String postId;

  /// Review likhne wale ka id ("Author" badge ke liye)
  final String postAuthorId;

  final RxList<Comment> comments = <Comment>[].obs;
  final RxInt totalCount;

  /// true jab tak comments aa rahe hain
  final RxBool isLoading = false.obs;

  /// true jab tak naya comment / reply bhej rahe hain
  final RxBool isSending = false.obs;

  /// null nahi to agla comment is top-level comment ka reply banega
  Comment? replyingTo;

  final textController = TextEditingController();
  final scrollController = ScrollController();
  final focusNode = FocusNode();

  final _service = CommentService();
  final AuthController _auth = Get.find<AuthController>();

  /// Logged in user (nahi mila to null)
  String get myId => _auth.currentUser.value?.id ?? '';

  /// Comment ya reply delete karne ka haq sirf apne comment par
  bool canDelete(Comment c) => myId.isNotEmpty && c.userId == myId;

  @override
  void onInit() {
    super.onInit();
    // Text mita diya to reply ka mode bhi khatam
    textController.addListener(() {
      if (textController.text.trim().isEmpty) replyingTo = null;
    });
    loadComments();
  }

  Future<void> loadComments() async {
    isLoading.value = true;
    try {
      final list = await _service.getComments(
        postId,
        authorId: postAuthorId,
      );
      comments.assignAll(list);
      // Server ki ginti (replies samet) sahi hoti hai
      totalCount.value = list.fold<int>(0, (n, c) => n + 1 + c.replies.length);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addComment() async {
    final text = textController.text.trim();
    if (text.isEmpty || isSending.value) return;

    final parent = replyingTo;
    isSending.value = true;
    try {
      final created = await _service.addComment(
        postId,
        text: text,
        parentId: parent?.id,
        authorId: postAuthorId,
      );

      if (parent == null) {
        comments.add(created);
      } else {
        final i = comments.indexWhere((c) => c.id == parent.id);
        if (i != -1) {
          final p = comments[i];
          comments[i] = p.copyWith(replies: [...p.replies, created]);
        }
      }
      replyingTo = null;
      textController.clear();
      _setCount(totalCount.value + 1);

      // naya comment dikhane ke liye neeche scroll
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    } finally {
      isSending.value = false;
    }
  }

  /// "Reply" dabane par input mein @username aa jata hai aur keyboard khulta hai.
  /// Reply hamesha top-level comment ke neeche jata hai.
  void startReply(Comment comment) {
    replyingTo = comment;
    textController.text = '@${comment.username} ';
    textController.selection = TextSelection.collapsed(
      offset: textController.text.length,
    );
    focusNode.requestFocus();
  }

  /// Like / unlike: turant badalta hai, server fail kare to wapas.
  Future<void> toggleLike(String id) async {
    final found = _find(id);
    if (found == null) return;
    final c = found;
    final wasLiked = c.isLiked;

    _replace(
      id,
      (x) => x.copyWith(
        isLiked: !wasLiked,
        likes: wasLiked ? x.likes - 1 : x.likes + 1,
      ),
    );

    try {
      if (wasLiked) {
        await _service.unlikeComment(id);
      } else {
        await _service.likeComment(id);
      }
    } on ApiException catch (e) {
      _replace(id, (x) => x.copyWith(isLiked: wasLiked, likes: c.likes));
      _showError(e.message);
    } catch (_) {
      _replace(id, (x) => x.copyWith(isLiked: wasLiked, likes: c.likes));
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    }
  }

  Future<void> deleteComment(Comment comment) async {
    try {
      await _service.deleteComment(comment.id);

      final topIndex = comments.indexWhere((c) => c.id == comment.id);
      if (topIndex != -1) {
        // parent delete hua to uske replies bhi chale gaye
        final removed = 1 + comments[topIndex].replies.length;
        comments.removeAt(topIndex);
        _setCount(totalCount.value - removed);
      } else {
        for (var i = 0; i < comments.length; i++) {
          final p = comments[i];
          if (p.replies.any((r) => r.id == comment.id)) {
            comments[i] = p.copyWith(
              replies: p.replies.where((r) => r.id != comment.id).toList(),
            );
            _setCount(totalCount.value - 1);
            break;
          }
        }
      }
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Server ka jawab samajh nahi aaya. Dobara try karein.');
    }
  }

  // ---------------------------------------------------------------------------

  Comment? _find(String id) {
    for (final c in comments) {
      if (c.id == id) return c;
      for (final r in c.replies) {
        if (r.id == id) return r;
      }
    }
    return null;
  }

  /// Top-level ho ya reply, jahan bhi id mile wahan change lagao
  void _replace(String id, Comment Function(Comment) change) {
    for (var i = 0; i < comments.length; i++) {
      final c = comments[i];
      if (c.id == id) {
        comments[i] = change(c);
        return;
      }
      final ri = c.replies.indexWhere((r) => r.id == id);
      if (ri != -1) {
        final replies = [...c.replies];
        replies[ri] = change(replies[ri]);
        comments[i] = c.copyWith(replies: replies);
        return;
      }
    }
  }

  /// Comments screen ki ginti + feed card par comment count
  void _setCount(int value) {
    totalCount.value = value < 0 ? 0 : value;
    if (Get.isRegistered<TabbarViewModel>()) {
      Get.find<TabbarViewModel>().updatePost(
        postId,
        (p) => p.copyWith(comments: totalCount.value),
      );
    }
  }

  void _showError(String message) {
    Get.snackbar('Oops', message, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}
