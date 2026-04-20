import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:umeed_app/data/models/user_model.dart';

class EditProfileLogic extends GetxController {
  final UserController userController = Get.find<UserController>();

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  // State
  var isLoading = false.obs;
  var selectedImage = Rxn<File>();
  String? newImageUrl;

  @override
  void onInit() {
    super.onInit();
    _fillUserData();
  }

  void _fillUserData() {
    final user = userController.user;
    if (user != null) {
      nameController.text = user.name ?? '';
      emailController.text = user.email;
      phoneController.text = user.phoneNumber ?? '';
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile =
          await picker.pickImage(source: source, imageQuality: 80);

      if (pickedFile != null) {
        selectedImage.value = File(pickedFile.path);
        Get.back(); // Close bottom sheet if open
        _uploadImage(selectedImage.value!);
      }
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to pick image: $e');
    }
  }

  Future<void> _uploadImage(File image) async {
    isLoading.value = true;
    try {
      final uid = userController.user?.uid;
      if (uid == null) {
        print('DEBUG: UID is null, cannot upload');
        return;
      }

      final storage = FirebaseStorage.instance;
      final path = 'user_profiles/$uid.jpg';
      final ref = storage.ref().child(path);

      // Upload the new image directly
      print('DEBUG: Starting upload to $path');
      final uploadTask = await ref.putFile(image);
      print('DEBUG: Upload completed with state: ${uploadTask.state}');

      // Step 3: Get the download URL only after upload completes
      if (uploadTask.state == TaskState.success) {
        newImageUrl = await ref.getDownloadURL();
        print('DEBUG: New image URL: $newImageUrl');

        // Update UI state immediately
        selectedImage.value = image;

        SnackbarUtils.showSuccess('Success', 'Image uploaded successfully!');
      } else {
        throw Exception(
            'Upload did not complete successfully: ${uploadTask.state}');
      }
    } on FirebaseException catch (e) {
      print(
          'DEBUG: FirebaseException during upload - Code: ${e.code}, Message: ${e.message}');
      SnackbarUtils.showError('Upload Failed', '${e.message} (${e.code})');
      selectedImage.value = null;
    } catch (e) {
      print('DEBUG: Unexpected error during upload: $e');
      SnackbarUtils.showError('Error', 'Failed to upload image');
      selectedImage.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveChanges() async {
    if (nameController.text.trim().isEmpty) {
      SnackbarUtils.showError('Validation Error', 'Name cannot be empty');
      return;
    }

    isLoading.value = true;
    try {
      final uid = userController.user?.uid;
      if (uid == null) return;

      final Map<String, dynamic> updates = {
        'name': nameController.text.trim(),
        'phoneNumber': phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
      };

      if (newImageUrl != null) {
        updates['photoUrl'] = newImageUrl;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update(updates);

      // Update local User Controller
      final currentUser = userController.user!;
      final UserModel updatedUser;

      if (currentUser is OrganizerModel) {
        updatedUser = OrganizerModel(
          uid: currentUser.uid,
          email: currentUser.email,
          name: updates['name'],
          photoUrl: updates['photoUrl'] ?? currentUser.photoUrl,
          dateRegistered: currentUser.dateRegistered,
          organizationName: currentUser.organizationName,
          phoneNumber: updates['phoneNumber'] ?? currentUser.phoneNumber,
        );
      } else {
        updatedUser = VolunteerModel(
          uid: currentUser.uid,
          email: currentUser.email,
          name: updates['name'],
          photoUrl: updates['photoUrl'] ?? currentUser.photoUrl,
          dateRegistered: currentUser.dateRegistered,
          totalTreesPlanted: (currentUser as VolunteerModel).totalTreesPlanted,
          phoneNumber: updates['phoneNumber'] ?? currentUser.phoneNumber,
        );
      }

      userController.setUser(updatedUser);

      SnackbarUtils.showSuccess('Success', 'Profile updated successfully!');
      Get.back(); // Go back to profile page
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to update profile: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
