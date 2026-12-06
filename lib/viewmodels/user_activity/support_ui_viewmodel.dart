// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tastetogether/models/user_activity/support_models.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// ViewModel of the Help and support screen.
class SupportController extends GetxController {
  final searchController = TextEditingController();

  /// What the user typed in "Search help articles".
  final searchQuery = ''.obs;

  /// id of the FAQ that is open (-1 = all closed). The design opens the first.
  final openFaqId = 1.obs;

  // The texts below are copied from the design.
  // TODO(backend): if FAQs are managed by the backend, load them from an API.
  List<FaqModel> get faqs => [
    FaqModel(
      id: 1,
      question: l10n.faq1Question,
      answer: l10n.faq1Answer,
    ),
    FaqModel(
      id: 2,
      question: l10n.faq2Question,
      answer: l10n.faq2Answer,
    ),
    FaqModel(
      id: 3,
      question: l10n.faq3Question,
      answer: l10n.faq3Answer,
    ),
    FaqModel(
      id: 4,
      question: l10n.faq4Question,
      answer: l10n.faq4Answer,
    ),
    FaqModel(
      id: 5,
      question: l10n.faq5Question,
      answer: l10n.faq5Answer,
    ),
  ];

  /// The FAQs that match the search text (all of them when the box is empty).
  /// Called inside an Obx, so the list rebuilds when searchQuery changes.
  List<FaqModel> get filteredFaqs {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return faqs;
    return faqs
        .where(
          (faq) =>
              faq.question.toLowerCase().contains(query) ||
              faq.answer.toLowerCase().contains(query),
        )
        .toList();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  /// Tap on a question: open it, or close it if it is already open.
  void toggleFaq(int id) {
    openFaqId.value = openFaqId.value == id ? -1 : id;
  }

  // ---------------------------------------------------------------------------
  // "Contact us" and "Report a problem" buttons
  // ---------------------------------------------------------------------------
  Future<void> contactUs() async {
    // PLACEHOLDER: the design only shows the button. What it should do is not
    // decided yet. Options:
    //  A) open a small form (message field + Send) and call the API below
    //  B) open the user's email app (needs a support email + url_launcher)
    //
    // BACKEND INTEGRATION (Submit support request)
    // Needed from backend: URL, request keys, success/error format.
    //
    // final request = SupportRequestModel(message: ...);
    // final response = await ApiServices.post(
    //   ApiEndpoints.supportRequestUrl,
    //   request.toJson(),
    // );
  }

  Future<void> reportProblem() async {
    // PLACEHOLDER: same situation as contactUs().
    //
    // BACKEND INTEGRATION (Report a problem)
    // Needed from backend: URL, request keys, whether it is the same endpoint
    // as contactUs() with a different "type".
    //
    // final response = await ApiServices.post(
    //   ApiEndpoints.reportProblemUrl,
    //   requestBody,
    // );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
