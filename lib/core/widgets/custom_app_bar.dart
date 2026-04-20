import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../themes/app_colors.dart';
import '../../features/startup/logic.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBackButton = false,
    this.onBackPressed,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(100);

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      return AppBar(
        backgroundColor: controller.isSwitched.value
            ? darkColors.panel
            : lightColors.panel,
        centerTitle: true,
        leading: showBackButton
            ? IconButton(
                onPressed: onBackPressed ?? () => Get.back(),
                icon: Icon(
                  Icons.arrow_back,
                  color: controller.isSwitched.value
                      ? darkColors.text
                      : lightColors.text,
                ),
              )
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: controller.isSwitched.value
                    ? darkColors.text
                    : lightColors.text,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 16,
                  color: controller.isSwitched.value
                      ? darkColors.accent
                      : lightColors.accent,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
          ],
        ),
        actions: actions,
        toolbarHeight: 100,
      );
    });
  }
}

