import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:umeed_app/app/routes.dart';
import 'package:umeed_app/core/widgets/premium_dialog.dart';
import 'package:umeed_app/data/repositories/auth_repository_impl.dart';

class SignupLogic extends GetxController {
  final AuthRepositoryImpl _authRepository = Get.find<AuthRepositoryImpl>();

  // State
  final RxBool isOrganizer = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController orgNameController = TextEditingController();

  // Toggle Role
  void toggleRole(bool value) {
    isOrganizer.value = value;
  }

  // Toggle Password Visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // Register
  Future<void> register() async {
    // Prevent double submission
    if (isLoading.value) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final orgName = orgNameController.text.trim();

    // Validation
    if (name.isEmpty) {
      PremiumDialog.show(
        title: "Missing Name",
        message: "Please enter your full name to continue.",
        isSuccess: false,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      PremiumDialog.show(
        title: "Invalid Email",
        message: "Please enter a valid email address.",
        isSuccess: false,
      );
      return;
    }

    if (password.isEmpty) {
      PremiumDialog.show(
        title: "Missing Password",
        message: "Please enter a password for your account.",
        isSuccess: false,
      );
      return;
    }

    if (password.length < 8) {
      PremiumDialog.show(
        title: "Weak Password",
        message: "Password must be at least 8 characters long.",
        isSuccess: false,
      );
      return;
    }

    if (isOrganizer.value && orgName.isEmpty) {
      PremiumDialog.show(
        title: "Missing Organization",
        message: "Please enter your organization name.",
        isSuccess: false,
      );
      return;
    }

    isLoading.value = true;

    final result = await _authRepository.register(
      name: name,
      email: email,
      password: password,
      role: isOrganizer.value ? 'Organizer' : 'Volunteer',
      organizationName: isOrganizer.value ? orgName : null,
    );

    result.fold(
      (failure) {
        PremiumDialog.show(
          title: "Registration Failed",
          message: failure.message,
          isSuccess: false,
        );
      },
      (user) {
        PremiumDialog.show(
          title: "Welcome Aboard!",
          message:
              "Your account has been successfully created as a ${isOrganizer.value ? 'Organizer' : 'Volunteer'}.",
          isSuccess: true,
          onConfirm: () => Get.offAllNamed(AppRoutes.bottomNav),
        );
      },
    );

    isLoading.value = false;
  }

  Future<void> signInWithGoogle() async {
    isLoading.value = true;
    final result = await _authRepository.signInWithGoogle();

    result.fold(
      (failure) {
        PremiumDialog.show(
          title: "Sign-In Failed",
          message: failure.message,
          isSuccess: false,
        );
      },
      (user) {
        PremiumDialog.show(
          title: "Welcome!",
          message: "Successfully signed in with Google.",
          isSuccess: true,
          onConfirm: () => Get.offAllNamed(AppRoutes.bottomNav),
        );
      },
    );

    isLoading.value = false;
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    orgNameController.dispose();
    super.onClose();
  }
}
