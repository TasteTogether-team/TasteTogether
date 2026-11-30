// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tastetogether/models/user_activity/support_models.dart';

class SupportController extends GetxController {
  final searchController = TextEditingController();

  final searchQuery = ''.obs;

  final openFaqId = 1.obs;

  final List<FaqModel> faqs = const [
    FaqModel(
      id: 1,
      question: 'How do I write a review?',
      answer: 'Tap the + button in the bottom bar, choose the restaurant, name the dish, give it a star rating and add a few words. Photos are optional.',
    ),
    FaqModel(
      id: 2,
      question: 'How are ratings calculated?',
      answer: 'A restaurant or dish rating is the average of all star ratings from reviewers. It updates whenever a new review is published.',
    ),
    FaqModel(
      id: 3,
      question: 'Can I edit or delete my review?',
      answer: 'Yes. Open your review from your profile, tap the menu and choose Edit or Delete.',
    ),
    FaqModel(
      id: 4,
      question: 'How do I report a review?',
      answer: 'Tap the menu on any review and choose Report. We look at every report and remove content that breaks the community rules.',
    ),
    FaqModel(
      id: 5,
      question: 'How do I delete my account?',
      answer: 'Go to Settings, then Privacy settings, then Delete account. This removes your profile and reviews for good.',
    ),
  ];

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

  void toggleFaq(int id) {
    openFaqId.value = openFaqId.value == id ? -1 : id;
  }

  Future<void> contactUs() async {
  }

  Future<void> reportProblem() async {
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
