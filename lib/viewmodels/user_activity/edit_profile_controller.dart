// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tastetogether/models/auth/auth_models.dart';
import 'package:tastetogether/viewmodels/user_activity/user_viewmodel.dart';
import 'package:tastetogether/l10n/l10n_helpers.dart';

/// ViewModel of the Edit Profile screen.
/// Fields UserViewModel.currentUser se bharte hain, Save par PATCH /users/me.
class EditProfileController extends GetxController {
  static const int bioMaxLength = 160; // "66 / 160" counter in the design

  /// Logged in user ka profile (Profile aur Settings wala hi controller),
  /// taake save ke baad dono screens par naam / bio turant badal jaye
  final UserViewModel user = Get.put(UserViewModel());

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final bioController = TextEditingController();

  /// true while loading / saving -> the button shows a spinner.
  final isLoading = false.obs;

  /// The photo the user just picked (null = none picked, show initials).
  /// NOTE: backend mein photo upload ka endpoint nahi, is liye ye abhi sirf
  /// screen par dikhti hai, server par nahi jati.
  final pickedImage = Rxn<File>();

  final ImagePicker picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  /// Fields ek baar bharte hain (save ke baad user ka likha hua na mitay).
  Future<void> loadProfile() async {
    if (user.currentUser.value == null) {
      isLoading.value = true;
      await user.loadProfile();
      isLoading.value = false;
    }
    fillFrom(user.currentUser.value);
  }

  void fillFrom(UserModel? u) {
    if (u == null) return;
    nameController.text = u.fullName;
    usernameController.text = u.username;
    bioController.text = u.bio;
  }

  Future<void> pickPhoto() async {
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery, // use ImageSource.camera for the camera
      maxWidth: 1024, // shrink big photos before they are shown
      imageQuality: 80,
    );
    if (file == null) return; // user closed the picker
    pickedImage.value = File(file.path);
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return l10n.fullNameRequired;
    return null;
  }

  String? validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) return l10n.usernameRequiredShort;
    if (value.contains(' ')) return l10n.usernameNoSpaces;
    return null;
  }

  /// Sirf badle hue fields bhejte hain. "Username already taken" jaisa error
  /// server ke message ke saath snackbar mein aata hai (UserViewModel dikhata hai).
  Future<void> saveProfile() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    final current = user.currentUser.value;
    final name = nameController.text.trim();
    final username = usernameController.text.trim();
    final bio = bioController.text.trim();

    final changes = <String, dynamic>{
      if (current == null || name != current.fullName) 'fullName': name,
      if (current == null || username != current.username)
        'username': username,
      if (current == null || bio != current.bio) 'bio': bio,
    };

    if (changes.isEmpty) {
      Get.back(); // kuch badla hi nahi
      return;
    }

    isLoading.value = true;
    final ok = await user.updateProfile(changes);
    isLoading.value = false;

    // success ka snackbar UserViewModel.updateProfile khud dikhata hai
    if (ok) Get.back();
  }

  @override
  void onClose() {
    nameController.dispose();
    usernameController.dispose();
    bioController.dispose();
    super.onClose();
  }
}
