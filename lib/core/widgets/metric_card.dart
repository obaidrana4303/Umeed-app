import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../themes/app_colors.dart';
import '../../features/startup/logic.dart';

class MetricCard extends StatelessWidget {
  final String value;
  final String label;
  final String? icon;

  const MetricCard({
    Key? key,
    required this.value,
    required this.label,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;

      return Container(
        padding: EdgeInsets.all(screenWidth * 0.04),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: controller.isSwitched.value
              ? darkColors.gradient
              : lightColors.gradient,
        ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Text(
                    icon!,
                    style: const TextStyle(fontSize: 24),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
                Text(
                  value,
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: controller.isSwitched.value
                        ? darkColors.text
                        : lightColors.text,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: controller.isSwitched.value
                        ? darkColors.text.withValues(alpha: 0.6)
                        : lightColors.text.withValues(alpha: 0.6),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
      );
    });
  }
}
