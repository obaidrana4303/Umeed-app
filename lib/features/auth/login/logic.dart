import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:umeed_app/app/routes.dart';
import 'package:umeed_app/core/widgets/premium_dialog.dart';
import 'package:umeed_app/data/repositories/auth_repository_impl.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/data/models/user_model.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';

class LoginLogic extends GetxController {
  final AuthRepositoryImpl _authRepository = Get.find<AuthRepositoryImpl>();

  final RxBool isOrganization = false.obs;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    if (isLoading.value) return;

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (!GetUtils.isEmail(email)) {
      PremiumDialog.show(
        title: "Invalid Email",
        message: "Please enter a valid email address to continue.",
        isSuccess: false,
      );
      return;
    }

    if (password.isEmpty) {
      PremiumDialog.show(
        title: "Missing Password",
        message: "Please enter your password to sign in.",
        isSuccess: false,
      );
      return;
    }

    isLoading.value = true;

    final result = await _authRepository.login(email, password);

    await result.fold(
      (failure) async {
        PremiumDialog.show(
          title: "Login Failed",
          message: failure.message,
          isSuccess: false,
        );
      },
      (user) async {
        await _handleLoginSuccess(user);
      },
    );

    isLoading.value = false;
  }

  Future<void> signInWithGoogle() async {
    isLoading.value = true;
    final result = await _authRepository.signInWithGoogle();

    await result.fold(
      (failure) async {
        PremiumDialog.show(
          title: "Sign-In Failed",
          message: failure.message,
          isSuccess: false,
        );
      },
      (user) async {
        await _handleLoginSuccess(user);
      },
    );

    isLoading.value = false;
  }

  Future<void> _handleLoginSuccess(UserModel user) async {
    final role = user.role.trim().toLowerCase();
    final isOrgChecked = isOrganization.value;

    // Condition 1: Role is 'organization' but checkbox is NOT checked.
    if (role == 'organization' && !isOrgChecked) {
      // Block login: Logout immediately to clear session
      await UserController.to.logout();

      PremiumDialog.show(
        title: "Action Required",
        message:
            "Your account is registered as an Organization. Please select 'Login as Organization' to continue.",
        isSuccess: false,
      );
      return;
    }

    // Condition 2: Checkbox IS checked, but role is NOT 'organization'.
    // Enforce strict matching for organization login attempts
    if (isOrgChecked && role != 'organization') {
      await UserController.to.logout();

      PremiumDialog.show(
        title: "Access Denied",
        message:
            "Your account is not registered as an Organization. Please uncheck 'Login as Organization' to login as a Volunteer.",
        isSuccess: false,
      );
      return;
    }

    // Valid Login
    UserController.to.setUser(user);

    SnackbarUtils.showSuccess(
      "Welcome Back!",
      "You have successfully signed in.",
    );
    Get.offAllNamed(AppRoutes.bottomNav);
  }
}
