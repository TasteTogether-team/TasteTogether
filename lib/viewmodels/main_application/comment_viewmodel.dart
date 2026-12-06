import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:tastetogether/utils/app_snack.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_add_model.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_like_model.dart';
import 'package:tastetogether/models/main_application/commentsapimodel/comment_model.dart';
import 'package:tastetogether/services/api/api_exception.dart';
import 'package:tastetogether/services/api_services/comment_service.dart';
import 'package:tastetogether/services/fcm/fcm_sender.dart';
import 'package:tastetogether/viewmodels/main_application/homefeed_tabbar_viewmodel.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';

class CommentsViewModel extends GetxController {
  CommentsViewModel({required this.reviewId, this.initialCount = 0});

  /// Jis review ke comments hain (Comments screen har review ke liye apna controller banati hai)
  final String reviewId;

  /// Post par jo count pehle se aata hai (list load hone tak yehi dikhta hai)
  final int initialCount;

  final CommentsService _commentsService = CommentsService();

  final RxList<CommentModel> comments = <CommentModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isAddingComment = false.obs;
  final RxBool isUpdatingLike = false.obs;
  final RxBool isDeletingComment = false.obs;

  final RxString errorMessage = ''.obs;

  // ---- UI state (Comments screen ke liye) ----
  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  final ScrollController scrollController = ScrollController();

  /// Jis comment ka reply likha ja raha hai (null = naya comment)
  final Rxn<CommentModel> replyingTo = Rxn<CommentModel>();

  final RxBool _loadedOnce = false.obs;

  /// Logged in user (UserViewModel se)
  Rxn<UserModel> get currentUser => Get.find<UserViewModel>().currentUser;

  /// Title ke saath wala count: load hone tak post wala, phir comments + replies
  int get totalCount {
    if (!_loadedOnce.value) return initialCount;
    var n = comments.length;
    for (final c in comments) {
      n += c.replies.length;
    }
    return n;
  }

  @override
  void onInit() {
    super.onInit();
    // build ke dauran state change na ho, isliye microtask mein load
    Future.microtask(() => fetchComments(reviewId));
  }

  @override
  void onClose() {
    textController.dispose();
    focusNode.dispose();
    scrollController.dispose();
    super.onClose();
  }

  // GET List Comments
  Future<void> fetchComments(String reviewId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _commentsService.getComments(reviewId);

      comments.assignAll(response.comments);
      _loadedOnce.value = true;

      // Home feed ke card par bhi yehi asli count dikhe (comment / reply / delete ke baad)
      if (Get.isRegistered<TabbarViewModel>()) {
        Get.find<TabbarViewModel>().setCommentCount(reviewId, totalCount);
      }
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // POST Add Comment
  Future<AddCommentResponseModel?> addComment({
    required String reviewId,
    required String text,
  }) async {
    try {
      isAddingComment.value = true;
      errorMessage.value = '';

      final response = await _commentsService.addComment(
        reviewId: reviewId,
        text: text,
      );

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isAddingComment.value = false;
    }
  }

  // POST Add Reply
  Future<AddCommentResponseModel?> addReply({
    required String reviewId,
    required String text,
    required String parentCommentId,
  }) async {
    try {
      isAddingComment.value = true;
      errorMessage.value = '';

      final response = await _commentsService.addComment(
        reviewId: reviewId,
        text: text,
        parentCommentId: parentCommentId,
      );

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isAddingComment.value = false;
    }
  }

  // POST Like Comment
  Future<CommentLikeModel?> likeComment({
    required String reviewId,
    required String commentId,
  }) async {
    try {
      isUpdatingLike.value = true;
      errorMessage.value = '';

      final response = await _commentsService.likeComment(commentId);

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isUpdatingLike.value = false;
    }
  }

  // DELETE Unlike Comment
  Future<CommentLikeModel?> unlikeComment({
    required String reviewId,
    required String commentId,
  }) async {
    try {
      isUpdatingLike.value = true;
      errorMessage.value = '';

      final response = await _commentsService.unlikeComment(commentId);

      await fetchComments(reviewId);
      return response;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return null;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return null;
    } finally {
      isUpdatingLike.value = false;
    }
  }

  // DELETE Comment
  Future<bool> deleteComment({
    required String reviewId,
    required String commentId,
  }) async {
    try {
      isDeletingComment.value = true;
      errorMessage.value = '';

      await _commentsService.deleteComment(commentId);

      await fetchComments(reviewId);
      return true;
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isDeletingComment.value = false;
    }
  }

  // Refresh Comments
  Future<void> refreshComments(String reviewId) async {
    await fetchComments(reviewId);
  }

  // ---- Screen ke actions (upar wali API methods par) ----

  void _showError(String fallback) {
    AppSnack.error(
      errorMessage.value.isEmpty ? fallback : errorMessage.value,
      title: 'Oops',
    );
  }

  /// Reply hamesha top level comment par hota hai (reply par reply bhi usi ke neeche)
  void startReply(CommentModel c) {
    final root = c.parentCommentId == null
        ? c
        : (comments.firstWhereOrNull((x) => x.id == c.parentCommentId) ?? c);
    replyingTo.value = root;
    focusNode.requestFocus();
  }

  void cancelReply() => replyingTo.value = null;

  /// Send button / keyboard send: comment ya reply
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
      _showError('Could not post your comment.');
      return;
    }
    // push: review ke malik ko, reply ho to parent comment ke author ko bhi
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
    if (response == null) _showError('Could not update your like.');
  }

  /// Apna comment / reply delete (long press ke sheet se)
  Future<void> deleteOwn(CommentModel c) async {
    if (isDeletingComment.value) return;
    final ok = await deleteComment(reviewId: reviewId, commentId: c.id);
    if (!ok) {
      _showError('Could not delete your comment.');
      return;
    }
    if (replyingTo.value?.id == c.id) replyingTo.value = null;
  }
}
