import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/features/startup/logic.dart';
import 'package:umeed_app/core/widgets/glass_primary_button.dart';
import 'package:umeed_app/core/widgets/premium_loader.dart';
import 'package:umeed_app/features/auth/signup/view.dart';
import 'dart:ui';
import 'logic.dart';

class LoginPage extends StatelessWidget {
  LoginPage({Key? key}) : super(key: key);

  final StartupLogic startupController = Get.isRegistered<StartupLogic>()
      ? Get.find<StartupLogic>()
      : Get.put(StartupLogic());
  final LoginLogic logic = Get.put(LoginLogic());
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
            // Background
            Container(color: colors.bg),

            // Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: isDark
                              ? [
                                  const Color(0xFF4ADE80), // Green 400
                                  const Color(0xFF06B6D4), // Cyan 500
                                ]
                              : [
                                  const Color(0xFF15803D), // Green 700
                                  const Color(0xFF0E7490), // Cyan 700
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: Text(
                          "Hello Again!",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: size.width * 0.09, // Responsive font size
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      SizedBox(height: verticalSpacing),
                      Text(
                        "Welcome back, You've\nbeen missed!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: size.width * 0.045,
                          color: colors.muted,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: size.height * 0.05),

                      // Email Field
                      _buildModernTextField(
                        hint: "Enter Email",
                        controller: logic.emailController,
                        colors: colors,
                        isDark: isDark,
                        width: size.width,
                      ),
                      SizedBox(height: verticalSpacing),

                      // Password Field
                      Obx(() => _buildModernTextField(
                            hint: "Password",
                            controller: logic.passwordController,
                            colors: colors,
                            isDark: isDark,
                            isPassword: !logic.isPasswordVisible.value,
                            suffixIcon: logic.isPasswordVisible.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            onSuffixTap: logic.togglePasswordVisibility,
                            width: size.width,
                          )),

                      // Forgot Password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text(
                            'Forgot Password?',
                            style: GoogleFonts.inter(
                              fontSize: size.width * 0.035,
                              color: colors.text.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: verticalSpacing),

                      // Organization Checkbox
                      Obx(() => Padding(
                            padding: EdgeInsets.only(bottom: verticalSpacing),
                            child: Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Checkbox(
                                    value: logic.isOrganization.value,
                                    onChanged: (value) =>
                                        logic.isOrganization.value = value!,
                                    activeColor: colors.accent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    side: BorderSide(
                                      color:
                                          colors.muted.withValues(alpha: 0.5),
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    "Login as Organization",
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: size.width * 0.035,
                                      color: colors.text,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),

                      // Sign In Button
                      Obx(
                        () => logic.isLoading.value
                            ? const PremiumLoader()
                            : GlassPrimaryButton(
                                text: "Sign In",
                                colors: colors,
                                enableSlide: false,
                                onTap: () {
                                  logic.login();
                                },
                              ),
                      ),

                      SizedBox(height: size.height * 0.05),

                      // Or continue with
                      Row(
                        children: [
                          Expanded(
                              child: Divider(
                                  color: colors.muted.withValues(alpha: 0.3))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "or continue with",
                              style: GoogleFonts.inter(
                                fontSize: size.width * 0.03,
                                color: colors.muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                              child: Divider(
                                  color: colors.muted.withValues(alpha: 0.3))),
                        ],
                      ),
                      SizedBox(height: verticalSpacing),

                      // Social Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildPremiumSocialButton(
                            imagePath:
                                "https://cdn-icons-png.flaticon.com/512/300/300221.png", // Google
                            colors: colors,
                            onTap: () => logic.signInWithGoogle(),
                            size: size.width * 0.18,
                          ),
                          SizedBox(width: size.width * 0.06),
                          _buildPremiumSocialButton(
                            icon: Icons.facebook,
                            iconColor: const Color(0xFF1877F2),
                            colors: colors,
                            size: size.width * 0.18,
                          ),
                        ],
                      ),

                      SizedBox(height: size.height * 0.05),

                      // Register
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              "Don't have an account?",
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: size.width * 0.035,
                                color: colors.muted,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Get.to(() => SignupPage()),
                            child: Text(
                              'Register User',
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

            // Back Button (Top Left)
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
                    border:
                        Border.all(color: colors.muted.withValues(alpha: 0.1)),
                  ),
                  child: Icon(Icons.arrow_back_ios_new,
                      size: 20, color: colors.text),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildModernTextField({
    required String hint,
    required BaseAppColors colors,
    required bool isDark,
    TextEditingController? controller,
    bool isPassword = false,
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
            color: const Color(0xFFB0BEC5), // Steely Grey
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          suffixIcon: suffixIcon != null
              ? GestureDetector(
                  onTap: onSuffixTap,
                  child: Icon(suffixIcon,
                      color: colors.muted.withValues(alpha: 0.6), size: 20),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildPremiumSocialButton({
    IconData? icon,
    String? imagePath,
    Color? iconColor,
    required BaseAppColors colors,
    VoidCallback? onTap,
    double size = 72,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.panel.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Center(
              child: imagePath != null
                  ? Image.network(imagePath, height: 32, width: 32)
                  : Icon(icon, color: iconColor, size: 32),
            ),
          ),
        ),
      ),
    );
  }
}
