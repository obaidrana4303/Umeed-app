import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import '../startup/logic.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      return Scaffold(
        backgroundColor: controller.isSwitched.value
            ? darkColors.bg
            : lightColors.bg,
        appBar: AppBar(
          backgroundColor: controller.isSwitched.value
              ? darkColors.panel
              : lightColors.panel,
          centerTitle: true,
          title: Text(
            'About',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: controller.isSwitched.value
                  ? darkColors.text
                  : lightColors.text,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // App Logo/Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: const Center(
                  child: Text(
                    '🌳',
                    style: TextStyle(fontSize: 60),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // App Name
              Text(
                'UMEED',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: controller.isSwitched.value
                      ? darkColors.text
                      : lightColors.text,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
              const SizedBox(height: 8),

              // Version
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 14,
                  color: controller.isSwitched.value
                      ? darkColors.muted
                      : lightColors.muted,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
              const SizedBox(height: 32),

              // Description
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Text(
                  'UMEED is a tree planting and environmental conservation app that helps you make a positive impact on the planet. Plant trees, track your environmental impact, and join a community of eco-warriors working together for a greener future.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: controller.isSwitched.value
                        ? darkColors.text
                        : lightColors.text,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Info Cards
              _buildInfoCard(
                controller,
                darkColors,
                lightColors,
                '📧',
                'Contact Us',
                'support@umeed.com',
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                controller,
                darkColors,
                lightColors,
                '🌐',
                'Website',
                'www.umeed.com',
              ),
              const SizedBox(height: 12),
              _buildInfoCard(
                controller,
                darkColors,
                lightColors,
                '📱',
                'Follow Us',
                '@umeed_official',
              ),
              const SizedBox(height: 32),

              // Credits
              Text(
                'Made with 💚 for the Planet',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: controller.isSwitched.value
                      ? darkColors.accent
                      : lightColors.accent,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '© 2024 UMEED. All rights reserved.',
                style: TextStyle(
                  fontSize: 12,
                  color: controller.isSwitched.value
                      ? darkColors.muted
                      : lightColors.muted,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildInfoCard(
    StartupLogic controller,
    DarkAppColors darkColors,
    LightAppColors lightColors,
    String icon,
    String title,
    String subtitle,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: controller.isSwitched.value
            ? darkColors.gradient
            : lightColors.gradient,
      ),
      child: Row(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: controller.isSwitched.value
                        ? darkColors.text
                        : lightColors.text,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: controller.isSwitched.value
                        ? darkColors.muted
                        : lightColors.muted,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

