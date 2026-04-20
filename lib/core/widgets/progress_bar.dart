import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../themes/app_colors.dart';
import '../../features/startup/logic.dart';

class CustomProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double height;
  final Color? backgroundColor;
  final Color? color;
  final Gradient? gradient;

  const CustomProgressBar({
    Key? key,
    required this.progress,
    this.height = 8,
    this.backgroundColor,
    this.color,
    this.gradient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor ??
              (controller.isSwitched.value
                  ? darkColors.bg
                  : lightColors.bg),
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ??
                  (controller.isSwitched.value
                      ? darkColors.accent
                      : lightColors.accent),
            ),
          ),
        ),
      );
    });
  }
}

