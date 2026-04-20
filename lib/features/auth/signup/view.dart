import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/glass_primary_button.dart';
import 'package:umeed_app/features/startup/logic.dart';
import 'logic.dart';

class SignupPage extends StatelessWidget {
  SignupPage({Key? key}) : super(key: key);

  final StartupLogic startupController = Get.isRegistered<StartupLogic>()
      ? Get.find<StartupLogic>()
      : Get.put(StartupLogic());
  final SignupLogic logic = Get.put(SignupLogic());
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = startupController.isSwitched.value;
      final BaseAppColors colors = isDark ? darkColors : lightColors;
      final size = MediaQuery.of(context).size;
      final double horizontalPadding = size.width * 0.06;
      final double verticalSpacing = size.height * 0.02;

      return Scaffold(
        backgroundColor: colors.bg,
        body: Stack(
          children: [
            // Background Gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [const Color(0xFF111827), const Color(0xFF064E3B)]
                      : [const Color(0xFFF3F4F6), const Color(0xFFD1FAE5)],
                ),
              ),
            ),
            // Glassmorphism Overlay
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(color: Colors.white.withValues(alpha: 0.05)),
            ),

            // Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header
                      Text(
                        "Create Account",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: size.width * 0.08,
                          fontWeight: FontWeight.bold,
                          color: colors.text,
                        ),
                      ),
                      SizedBox(height: verticalSpacing / 2),
                      Text(
                        "Join our greener community",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: size.width * 0.04,
                          color: colors.muted,
                        ),
                      ),
                      SizedBox(height: size.height * 0.04),

                      // Role Toggle
                      _buildRoleToggle(colors, size.width),
                      SizedBox(height: size.height * 0.04),

                      // Full Name
                      _buildModernTextField(
                        hint: "Full Name",
                        controller: logic.nameController,
                        colors: colors,
                        isDark: isDark,
                        icon: Icons.person_outline,
                        width: size.width,
                      ),
                      SizedBox(height: verticalSpacing),

                      // Email
                      _buildModernTextField(
                        hint: "Email Address",
                        controller: logic.emailController,
                        colors: colors,
                        isDark: isDark,
                        icon: Icons.email_outlined,
                        width: size.width,
                      ),
                      SizedBox(height: verticalSpacing),

                      // Password
                      Obx(
                        () => _buildModernTextField(
                          hint: "Password",
                          controller: logic.passwordController,
                          colors: colors,
                          isDark: isDark,
                          isPassword: !logic.isPasswordVisible.value,
                          icon: Icons.lock_outline,
                          suffixIcon: logic.isPasswordVisible.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          onSuffixTap: logic.togglePasswordVisibility,
                          width: size.width,
                        ),
                      ),
                      SizedBox(height: verticalSpacing),

                      // Organization Name (Dynamic)
                      Obx(
                        () => logic.isOrganizer.value
                            ? Padding(
                                padding: EdgeInsets.only(
                                  bottom: verticalSpacing,
                                ),
                                child: _buildModernTextField(
                                  hint: "Organization Name",
                                  controller: logic.orgNameController,
                                  colors: colors,
                                  isDark: isDark,
                                  icon: Icons.business_outlined,
                                  width: size.width,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      SizedBox(height: verticalSpacing),

                      // Register Button
                      Obx(
                        () => logic.isLoading.value
                            ? const CircularProgressIndicator()
                            : GlassPrimaryButton(
                                text: "Create Account",
                                colors: colors,
                                enableSlide: false,
                                onTap: () => logic.register(),
                              ),
                      ),

                      SizedBox(height: size.height * 0.04),

                      // Or continue with
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: colors.muted.withValues(alpha: 0.3),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "or sign up with",
                              style: GoogleFonts.inter(
                                fontSize: size.width * 0.03,
                                color: colors.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: colors.muted.withValues(alpha: 0.3),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: verticalSpacing),

                      // Google Button
                      _buildPremiumSocialButton(
                        imagePath:
                            "https://cdn-icons-png.flaticon.com/512/300/300221.png", // Google
                        colors: colors,
                        height: size.height * 0.07,
                        onTap: () => logic.signInWithGoogle(),
                      ),

                      SizedBox(height: size.height * 0.05),

                      // Login Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              "Already have an account?",
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: size.width * 0.035,
                                color: colors.muted,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Get.back(),
                            child: Text(
                              'Login here',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: size.width * 0.035,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Back Button
            Positioned(
              top: size.height * 0.06,
              left: size.width * 0.06,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors.panel.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.muted.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: colors.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRoleToggle(BaseAppColors colors, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.panel.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.muted.withValues(alpha: 0.1)),
      ),
      child: Obx(
        () => Row(
          children: [
            _buildRoleTab(
              "Volunteer",
              !logic.isOrganizer.value,
              colors,
              () => logic.toggleRole(false),
            ),
            _buildRoleTab(
              "Organizer",
              logic.isOrganizer.value,
              colors,
              () => logic.toggleRole(true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleTab(
    String text,
    bool isSelected,
    BaseAppColors colors,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? colors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : colors.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernTextField({
    required String hint,
    required BaseAppColors colors,
    required bool isDark,
    TextEditingController? controller,
    bool isPassword = false,
    IconData? icon,
    IconData? suffixIcon,
    VoidCallback? onSuffixTap,
    double? width,
  }) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: isDark ? colors.panel : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: GoogleFonts.inter(
          color: colors.text,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
            color: const Color(0xFFB0BEC5),
            fontSize: 15,
          ),
          prefixIcon: icon != null
              ? Icon(icon, color: colors.muted.withValues(alpha: 0.6), size: 20)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ),
          suffixIcon: suffixIcon != null
              ? GestureDetector(
                  onTap: onSuffixTap,
                  child: Icon(
                    suffixIcon,
                    color: colors.muted.withValues(alpha: 0.6),
                    size: 20,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildPremiumSocialButton({
    String? imagePath,
    required BaseAppColors colors,
    double height = 56,
    VoidCallback? onTap,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: colors.panel.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (imagePath != null)
                  Image.network(imagePath, height: 24, width: 24),
                const SizedBox(width: 12),
                Text(
                  "Sign up with Google",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
