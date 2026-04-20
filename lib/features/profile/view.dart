import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import '../../core/themes/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../startup/logic.dart';
import 'logic.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Try to find existing logic, or create new one
    final ProfileLogic logic = Get.isRegistered<ProfileLogic>()
        ? Get.find<ProfileLogic>()
        : Get.put(ProfileLogic());
    final StartupLogic controller = Get.find<StartupLogic>();
    final UserController userController = Get.find<UserController>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Obx(() {
      return Scaffold(
        backgroundColor:
            controller.isSwitched.value ? darkColors.bg : lightColors.bg,
        appBar: AppBar(
          backgroundColor: controller.isSwitched.value
              ? darkColors.panel
              : lightColors.panel,
          centerTitle: true,
          title: Text(
            'Profile',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: controller.isSwitched.value
                  ? darkColors.text
                  : lightColors.text,
            ),
          ),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Info Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(screenWidth * 0.05),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Profile Avatar
                    Container(
                      width: screenWidth * 0.22,
                      height: screenWidth * 0.22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: controller.isSwitched.value
                            ? darkColors.accent.withValues(alpha: 0.9)
                            : lightColors.accent.withValues(alpha: 0.9),
                        border: Border.all(
                          color: Colors.white24,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: (userController.user?.photoUrl?.isNotEmpty == true)
                            ? Image.network(
                                userController.user!.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildInitialAvatar(userController, screenWidth),
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              )
                            : _buildInitialAvatar(userController, screenWidth),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      userController.user?.name ?? 'Guest User',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.outfit(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: controller.isSwitched.value
                            ? darkColors.text
                            : lightColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      userController.user?.email ?? 'No Email',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: controller.isSwitched.value
                            ? darkColors.muted
                            : lightColors.muted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              SizedBox(height: screenHeight * 0.03),

              // Theme Toggle Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          controller.isSwitched.value
                              ? Icons.dark_mode
                              : Icons.light_mode,
                          color: controller.isSwitched.value
                              ? darkColors.accent
                              : lightColors.accent,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          controller.isSwitched.value
                              ? 'Dark Mode'
                              : 'Light Mode',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: controller.isSwitched.value
                                ? darkColors.text
                                : lightColors.text,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: controller.isSwitched.value,
                      onChanged: (value) {
                        controller.changeTheme(value);
                      },
                      activeThumbColor: controller.isSwitched.value
                          ? darkColors.accent
                          : lightColors.accent,
                      activeTrackColor: (controller.isSwitched.value
                              ? darkColors.accent
                              : lightColors.accent)
                          .withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              SizedBox(height: screenHeight * 0.01),


              // Settings Section
              Text(
                'Settings',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: controller.isSwitched.value
                      ? darkColors.text
                      : lightColors.text,
                ),
              ),
              const SizedBox(height: 12),

              // Grouped Settings Card
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: controller.isSwitched.value
                      ? darkColors.panel.withValues(alpha: 0.5)
                      : lightColors.panel.withValues(alpha: 0.5),
                  border: Border.all(
                    color: controller.isSwitched.value
                        ? darkColors.accent.withValues(alpha: 0.1)
                        : lightColors.accent.withValues(alpha: 0.1),
                  ),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: logic.settingsItems.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    color: controller.isSwitched.value
                        ? darkColors.accent.withValues(alpha: 0.05)
                        : lightColors.accent.withValues(alpha: 0.05),
                    indent: 16,
                    endIndent: 16,
                  ),
                  itemBuilder: (context, index) {
                    final item = logic.settingsItems[index];
                    return ListTile(
                      key: ValueKey('setting_$index'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      title: Text(
                        item['title'],
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: controller.isSwitched.value
                              ? darkColors.text
                              : lightColors.text,
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: controller.isSwitched.value
                            ? darkColors.muted
                            : lightColors.muted,
                      ),
                      onTap: () {
                        final route = item['route'];
                        if (route != null) {
                          Get.toNamed(route);
                        }
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              // Logout Button
              CustomButton(
                text: 'Sign Out',
                onPressed: () {
                  Get.defaultDialog(
                    title: 'Log Out',
                    middleText: 'Are you sure you want to sign out from your Umeed account?',
                    textConfirm: 'Log Out',
                    textCancel: 'Cancel',
                    confirmTextColor: Colors.white,
                    buttonColor: controller.isSwitched.value ? darkColors.accent : lightColors.accent,
                    onConfirm: () async {
                      Get.back();
                      final userController = Get.find<UserController>();
                      await userController.logout();
                    },
                  );
                },
                type: ButtonType.secondary,
                width: double.infinity,
              ),
              const SizedBox(height: 120), // Padding for Bottom Navigation Bar
            ],
          ),
        ),
      );
    });
  }

  Widget _buildInitialAvatar(UserController userController, double screenWidth) {
    return Center(
      child: Text(
        userController.user?.name?.isNotEmpty == true
            ? userController.user!.name![0].toUpperCase()
            : 'U',
        style: TextStyle(
          fontSize: screenWidth * 0.08,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontFamily: GoogleFonts.outfit().fontFamily,
        ),
      ),
    );
  }
}
