import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_add_model.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_like_model.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/comment_service.dart';
import 'package:tastetogether/services/FCM/fcm_sender.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_tabbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';

class CommentsViewModel extends GetxController {
  CommentsViewModel({required this.reviewId, this.initialCount = 0});

  final String reviewId;

  final int initialCount;

  final CommentsService commentsService = CommentsService();

  final RxList<CommentModel> comments = <CommentModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isAddingComment = false.obs;
  final RxBool isUpdatingLike = false.obs;
  final RxBool isDeletingComment = false.obs;

  final RxString errorMessage = ''.obs;

  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  final ScrollController scrollController = ScrollController();

  final Rxn<CommentModel> replyingTo = Rxn<CommentModel>();

  final RxBool hasLoadedOnce = false.obs;

  Rxn<UserModel> get currentUser => Get.find<UserViewModel>().currentUser;

  int get totalCount {
    if (!hasLoadedOnce.value) return initialCount;
    var n = comments.length;
    for (final c in comments) {
      n += c.replies.length;
    }
    return n;
  }

  @override
  void onInit() {
    super.onInit();

    Future.microtask(() => fetchComments(reviewId));
  }

  @override
  void onClose() {
    textController.dispose();
    focusNode.dispose();
    scrollController.dispose();
    super.onClose();
  }

  Future<void> fetchComments(String reviewId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await commentsService.getComments(reviewId);

      comments.assignAll(response.comments);
      hasLoadedOnce.value = true;

      if (Get.isRegistered<TabbarViewModel>()) {
        Get.find<TabbarViewModel>().setCommentCount(reviewId, totalCount);
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<AddCommentResponseModel?> addComment({
    required String reviewId,
    required String text,
  }) async {
    try {
      isAddingComment.value = true;
      errorMessage.value = '';

      final response = await commentsService.addComment(
        reviewId: reviewId,
        text: text,
      );

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isAddingComment.value = false;
    }
  }

  Future<AddCommentResponseModel?> addReply({
    required String reviewId,
    required String text,
    required String parentCommentId,
  }) async {
    try {
      isAddingComment.value = true;
      errorMessage.value = '';

      final response = await commentsService.addComment(
        reviewId: reviewId,
        text: text,
        parentCommentId: parentCommentId,
      );

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isAddingComment.value = false;
    }
  }

  Future<CommentLikeModel?> likeComment({
    required String reviewId,
    required String commentId,
  }) async {
    try {
      isUpdatingLike.value = true;
      errorMessage.value = '';

      final response = await commentsService.likeComment(commentId);

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isUpdatingLike.value = false;
    }
  }

  Future<CommentLikeModel?> unlikeComment({
    required String reviewId,
    required String commentId,
  }) async {
    try {
      isUpdatingLike.value = true;
      errorMessage.value = '';

      final response = await commentsService.unlikeComment(commentId);

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isUpdatingLike.value = false;
    }
  }

  Future<bool> deleteComment({
    required String reviewId,
    required String commentId,
  }) async {
    try {
      isDeletingComment.value = true;
      errorMessage.value = '';

      await commentsService.deleteComment(commentId);

      await fetchComments(reviewId);
      return true;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isDeletingComment.value = false;
    }
  }

  Future<void> refreshComments(String reviewId) async {
    await fetchComments(reviewId);
  }

  void showError(String fallback) {
    Get.snackbar(
      'Oops',
      errorMessage.value.isEmpty ? fallback : errorMessage.value,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void startReply(CommentModel c) {
    final root = c.parentCommentId == null
        ? c
        : (comments.firstWhereOrNull((x) => x.id == c.parentCommentId) ?? c);
    replyingTo.value = root;
    focusNode.requestFocus();
  }

  void cancelReply() => replyingTo.value = null;

  Future<void> submit() async {
    final text = textController.text.trim();
    if (text.isEmpty || isAddingComment.value) return;

    final parent = replyingTo.value;
    final response = parent == null
        ? await addComment(reviewId: reviewId, text: text)
        : await addReply(
            reviewId: reviewId,
            text: text,
            parentCommentId: parent.id,
          );

    if (response == null) {
      showError('Could not post your comment.');
      return;
    }

    FcmSender.notifyComment(reviewId: reviewId, parentAuthorId: parent?.userId);
    textController.clear();
    replyingTo.value = null;
    focusNode.unfocus();
  }

  Future<void> toggleLike(CommentModel c) async {
    if (isUpdatingLike.value) return;
    final response = c.isLiked
        ? await unlikeComment(reviewId: reviewId, commentId: c.id)
        : await likeComment(reviewId: reviewId, commentId: c.id);
    if (response == null) showError('Could not update your like.');
  }

  Future<void> deleteOwn(CommentModel c) async {
    if (isDeletingComment.value) return;
    final ok = await deleteComment(reviewId: reviewId, commentId: c.id);
    if (!ok) {
      showError('Could not delete your comment.');
      return;
    }
    if (replyingTo.value?.id == c.id) replyingTo.value = null;
  }
}
